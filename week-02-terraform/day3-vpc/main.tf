locals {
  env = terraform.workspace
}


module "vpc_dev" {
    source = "./modules/vpc"
    env = local.env
    vpc_cidr = "10.0.0.0/16"
    public_subnet_cidrs = {
        "1a" = { cidr = "10.0.1.0/24", az = "us-east-1a" }
        "1b" = { cidr = "10.0.2.0/24", az = "us-east-1b" }
    }
    private_subnet_cidrs = {
        "1a" = { cidr = "10.0.10.0/24", az = "us-east-1a" }
        "1b" = { cidr = "10.0.11.0/24", az = "us-east-1b" }
    }
}


module "bastion_server" {
  source = "./modules/ec2"
    env = local.env
    name = "bastion"
    vpc_id = module.vpc_dev.vpc_id
    subnet_id = module.vpc_dev.public_subnet_ids[0]
    is_public = true
    key_name = "devops-recovery"

}

module "app" {
  source = "./modules/ec2"

  env = local.env
  name = "app"
  vpc_id = module.vpc_dev.vpc_id
  subnet_id = module.vpc_dev.private_subnet_ids[0]
  is_public = false
  key_name = "devops-recovery"
}


module "rds" {
  source = "./modules/rds"
  env = local.env
  vpc_id = module.vpc_dev.vpc_id
  private_subnet_ids = module.vpc_dev.private_subnet_ids
  app_security_group_id = module.app.security_group
  db_password = var.db_password
}