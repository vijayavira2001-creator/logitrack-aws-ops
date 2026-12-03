provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = "logitrack-aws-ops"
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "environment" {
  type    = string
  default = "dev"
}

module "vpc" {
  source = "../../modules/vpc"

  name                 = "logitrack-${var.environment}"
  azs                  = ["ap-south-1a", "ap-south-1b"]
  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]
  db_subnet_cidrs      = ["10.0.21.0/24", "10.0.22.0/24"]
  single_nat_gateway   = true
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}
module "security_groups" {
  source = "../../modules/security-groups"

  name     = "logitrack-${var.environment}"
  vpc_id   = module.vpc.vpc_id
  app_port = 8080
  db_port  = 5432
}

module "iam" {
  source = "../../modules/iam"

  name        = "logitrack-${var.environment}"
  secret_arns = [module.rds.secret_arn]
}

module "rds" {
  source = "../../modules/rds"

  name          = "logitrack-${var.environment}"
  db_subnet_ids = module.vpc.db_subnet_ids
  db_sg_id      = module.security_groups.db_sg_id
  multi_az      = false
}