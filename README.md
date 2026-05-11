# aws-infra-terraform

Hands-on AWS infrastructure built with Terraform from scratch.
Covers remote state, reusable modules, 3-tier architecture, multi-environment workspaces.

---

## What's in here

| Folder | What it builds |
|---|---|
| `week-01-bash/` | Bash scripts: argument parsing, error handling, URL checker |
| `week-02-terraform/day1-basics/` | S3 bucket, remote backend, S3 native state locking |
| `week-02-terraform/day2-modules/` | Reusable S3 module called twice (dev + prod) with conditional encryption |
| `week-02-terraform/day3-vpc/` | Full 3-tier AWS architecture (see below) |

---

## 3-Tier AWS Architecture (day3-vpc)

Modular Terraform that builds a production-pattern 3-tier architecture from scratch.

```
                        Internet
                           │
                    ┌──────▼──────┐
                    │     IGW     │
                    └──────┬──────┘
              ┌────────────┴────────────┐
              │       Public Subnet     │
              │  us-east-1a  us-east-1b │
              │  [Bastion]   [NAT GW]   │
              └────────────┬────────────┘
                           │ (NAT)
              ┌────────────┴────────────┐
              │       Private Subnet    │
              │  us-east-1a  us-east-1b │
              │  [App EC2]   [RDS MySQL]│
              └─────────────────────────┘
```

**Resources created:** VPC + IGW + 2 public subnets + 2 private subnets + EIP + NAT Gateway + 2 route tables + 4 route table associations + Bastion EC2 + App EC2 + Security Groups + RDS MySQL + DB subnet group = ~20 resources

### Modules

- **`modules/vpc/`** — VPC, IGW, public/private subnets across 2 AZs, EIP, NAT Gateway, route tables
- **`modules/ec2/`** — Bastion (public) + App (private) with SG isolation. Uses `data` source for latest AL2023 AMI
- **`modules/rds/`** — MySQL 8.0 in private subnet. SG-to-SG ingress (not CIDR) from app tier

### Key patterns used

- `for_each` with map-based subnet definitions (not `count` — keys are stable, no destroy/recreate on removal)
- S3 remote backend with native locking (`use_lockfile = true`) — no DynamoDB needed (AWS provider 5.x)
- Terraform workspaces for dev/prod with env-specific sizing via ternary
- `sensitive = true` on outputs + `TF_VAR_*` for secrets (never in tfvars/git)
- SG-to-SG ingress for RDS → auto-scaling safe, no hardcoded IPs
- `depends_on` for NAT Gateway sequencing

### How to use

```bash
# Prerequisites: AWS CLI configured, SSH key pair imported
aws ec2 import-key-pair --key-name devops-recovery \
  --public-key-material fileb://~/.ssh/devops-recovery.pub

# Deploy
cd week-02-terraform/day3-vpc
export TF_VAR_db_password='YourSecurePassword'
terraform init
terraform plan
terraform apply

# Switch to prod workspace
terraform workspace new prod
terraform apply   # uses t3.small instead of t3.micro automatically

# Destroy when done (avoid NAT Gateway costs)
terraform destroy
```

### Validated end-to-end

- SSH: local → bastion (public IP) → app (private IP via SG rule)
- NAT: `curl ifconfig.me` from app instance returns NAT EIP, not app IP
- DB: MySQL connection from app instance to RDS endpoint on port 3306

---

## Remote State Setup

State is stored in S3 with native locking. Bootstrap (one-time):

```bash
ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
BUCKET="hamza-terraform-state-${ACCOUNT}"

aws s3api create-bucket --bucket "$BUCKET" --region us-east-1
aws s3api put-bucket-versioning --bucket "$BUCKET" \
  --versioning-configuration Status=Enabled
aws s3api put-bucket-encryption --bucket "$BUCKET" \
  --server-side-encryption-configuration \
  '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
```

---

## Certifications

- AWS Solutions Architect Associate
- AWS SysOps Administrator Associate
- AWS Developer Associate

---

## In progress

- Docker: multi-stage builds, <100MB images
- Kubernetes: EKS cluster via Terraform, IRSA, ALB ingress controller
- GitHub Actions: OIDC → AWS (no static keys), full deploy pipeline
- Python/boto3: unused EC2 finder, S3 cost analyzer
