# Week 2 — Terraform Core + Modules

Goal: Build production-grade modular Terraform, deploy 3-tier AWS architecture.

---

## Day 1 — Setup + State + Remote Backend

### Bootstrap state bucket (one-time, manual)
```bash
ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
BUCKET="hamza-terraform-state-${ACCOUNT}"

aws s3api create-bucket --bucket "$BUCKET" --region us-east-1
aws s3api put-bucket-versioning --bucket "$BUCKET" --versioning-configuration Status=Enabled
aws s3api put-bucket-encryption --bucket "$BUCKET" \
  --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
aws s3api put-public-access-block --bucket "$BUCKET" \
  --public-access-block-configuration "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"
```

### providers.tf (modern, S3 native locking)
```hcl
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
  backend "s3" {
    bucket       = "hamza-terraform-state-<ACCOUNT>"
    key          = "project-name/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true   # native S3 locking — no DynamoDB needed
  }
}

provider "aws" {
  region = "us-east-1"
}
```

### Commands
```bash
terraform init
terraform plan
terraform apply
terraform destroy
terraform state list
terraform state show <addr>
terraform output
```

---

## Day 2 — Modules Basics (S3)

### Folder structure
```
day2-modules/
├── modules/s3_bucket/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
├── main.tf
├── variables.tf
├── outputs.tf
└── providers.tf
```

### Pattern — call module twice with different env
```hcl
module "app_bucket_dev" {
  source             = "./modules/s3_bucket"
  bucket_name        = "hamza-app-dev-${random_id.suffix.hex}"
  env                = "dev"
  versioning_enabled = true
  encryption_enabled = true
}

module "app_bucket_prod" {
  source             = "./modules/s3_bucket"
  bucket_name        = "hamza-app-prod-${random_id.suffix.hex}"
  env                = "prod"
  versioning_enabled = true
  encryption_enabled = true
}

resource "random_id" "suffix" { byte_length = 4 }
```

### Conditional resource — `count` + ternary
```hcl
resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  count  = var.encryption_enabled ? 1 : 0
  bucket = aws_s3_bucket.this.id
  rule {
    apply_server_side_encryption_by_default { sse_algorithm = "AES256" }
  }
}
```

### Module source options
```hcl
source = "./modules/vpc"                                          # local
source = "git::https://github.com/user/repo.git//modules/vpc?ref=v1.0.0"  # git tag
source = "terraform-aws-modules/vpc/aws"                          # registry
source = "s3::https://s3.amazonaws.com/bucket/vpc.zip"            # S3
```

---

## Day 3 — VPC Module

### What it builds
- VPC + IGW
- 2 public subnets (across AZs)
- 2 private subnets
- NAT Gateway in public[0]
- Public route table → IGW
- Private route table → NAT
- Route table associations

### Key patterns
```hcl
# count + count.index for list iteration
resource "aws_subnet" "public" {
  count                   = length(var.public_subnet_cidrs)
  vpc_id                  = aws_vpc.this.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.azs[count.index]
  map_public_ip_on_launch = true
}

# depends_on for sequencing
resource "aws_nat_gateway" "this" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id
  depends_on    = [aws_internet_gateway.this]
}
```

### Output a list
```hcl
output "public_subnet_ids" {
  value = aws_subnet.public[*].id   # splat
}
```

---

## Day 4 — EC2 Module + Security Groups

### Patterns
```hcl
# data source — read existing AMI
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

# stateful SG
resource "aws_security_group" "this" {
  vpc_id = var.vpc_id
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allow_ssh_from]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
```

### Key pair (one-time)
```bash
ssh-keygen -t rsa -b 4096 -f ~/.ssh/devops-recovery -N ""
aws ec2 import-key-pair --key-name devops-recovery \
  --public-key-material fileb://$HOME/.ssh/devops-recovery.pub
```

### Test bastion → app
```bash
# Local → bastion
ssh -i ~/.ssh/devops-recovery ec2-user@<BASTION_IP>

# Copy key onto bastion
scp -i ~/.ssh/devops-recovery ~/.ssh/devops-recovery ec2-user@<BASTION_IP>:~/.ssh/

# bastion → app
ssh -i ~/.ssh/devops-recovery ec2-user@<APP_PRIVATE_IP>

# Prove NAT works (from app)
curl https://ifconfig.me   # returns NAT EIP, not app IP
```

---

## Day 5 — RDS Module

### Key concepts
- **DB subnet group** = WHERE RDS can run (subnets/AZs)
- **Security group** = WHO can talk to RDS (ports/CIDRs)
- SG-to-SG ingress (best practice for service-to-service)
- `sensitive = true` hides from logs but NOT state file
- `TF_VAR_*` env var for secrets, never tfvars

### Pattern
```hcl
resource "aws_security_group" "this" {
  vpc_id = var.vpc_id
  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [var.app_security_group_id]   # SG, not CIDR
  }
}

resource "aws_db_instance" "this" {
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = var.instance_class
  allocated_storage      = 20
  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.this.id]
  skip_final_snapshot    = true
  publicly_accessible    = false
}
```

### Run
```bash
export TF_VAR_db_password='SuperSecret123!'
terraform apply
```

### Test from app instance
```bash
sudo dnf install -y mariadb105
mysql -h <RDS_ENDPOINT> -u dbadmin -p<PASSWORD> appdb
```

---

## Day 6 — Workspaces

### Commands
```bash
terraform workspace list
terraform workspace new prod
terraform workspace select prod
terraform workspace show
```

### Code pattern
```hcl
locals {
  env = terraform.workspace
}

# environment-specific sizing
instance_type = local.env == "prod" ? "t3.small" : "t3.micro"
vpc_cidr      = local.env == "prod" ? "10.1.0.0/16" : "10.0.0.0/16"
```

### State path in S3
```
project/terraform.tfstate              # default workspace
env:/prod/project/terraform.tfstate    # prod workspace
```

---

## Day 7 — for_each, dynamic blocks, state surgery

### count vs for_each (THE interview question)

| | count | for_each |
|---|---|---|
| Iterates over | number | map or set |
| Address | `[0]` | `["key"]` |
| Identity | position | name |
| Remove middle item | shifts all (destroys/recreates) | only removes that one |

### for_each pattern
```hcl
variable "public_subnets" {
  type = map(object({ cidr = string, az = string }))
}

resource "aws_subnet" "public" {
  for_each          = var.public_subnets
  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az
  tags              = { Name = "${var.env}-public-${each.key}" }
}

# Call site
public_subnets = {
  "1a" = { cidr = "10.0.1.0/24", az = "us-east-1a" }
  "1b" = { cidr = "10.0.2.0/24", az = "us-east-1b" }
}
```

### For expression — convert map to list
```hcl
output "public_subnet_ids" {
  value = [for s in aws_subnet.public : s.id]
}
```

### Get first element of map
```hcl
subnet_id = values(aws_subnet.public)[0].id
```

### State surgery
```bash
terraform state list
terraform state show aws_s3_bucket.x
terraform state mv aws_s3_bucket.old aws_s3_bucket.new
terraform state rm aws_s3_bucket.x
terraform import aws_s3_bucket.x my-bucket-name
```

---

## Drill Q&A

**Q: count vs for_each?**
> count = number/position. for_each = map/key. Use for_each for anything with identity.

**Q: Why for_each safer?**
> Removing from middle of count list shifts indexes, destroys/recreates wrong resources. for_each keys are stable.

**Q: State locking in 2026?**
> S3 native via `use_lockfile = true`. No DynamoDB needed since AWS provider 5.x.

**Q: terraform import?**
> Brings existing resource into state. Doesn't generate code — you write the .tf yourself.

**Q: data vs resource?**
> resource = create/manage. data = read-only lookup of existing resource.

**Q: Why SG reference vs CIDR for service-to-service?**
> SG-to-SG works regardless of IP changes. CIDRs break with autoscaling/replacement.

**Q: terraform.workspace use?**
> Returns current workspace name. Use with `locals.env` to make code env-aware.

**Q: Why state file NEVER deleted by terraform destroy?**
> destroy removes resources. State is Terraform's own bookkeeping — gets updated to empty, file remains.

---

## Portfolio Bullet (after Week 2)

> "Built modular Terraform 3-tier AWS infrastructure — VPC (public/private subnets across AZs, IGW, NAT), EC2 (bastion + app with SG isolation), RDS MySQL (private subnet, SG-to-SG access). Validated network isolation end-to-end. Multi-environment via workspaces. Remote state in S3 with native locking."
