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

variable "alert_email" {
  type        = string
  description = "Email for CloudWatch alarm notifications"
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
  backup_retention_days = 1
}
module "alb" {
  source = "../../modules/alb"

  name              = "logitrack-${var.environment}"
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  alb_sg_id         = module.security_groups.alb_sg_id
  app_port          = 8080
}

module "asg" {
  source = "../../modules/asg"

  name                  = "logitrack-${var.environment}"
  private_subnet_ids    = module.vpc.private_subnet_ids
  app_sg_id             = module.security_groups.app_sg_id
  instance_profile_name = module.iam.instance_profile_name
  target_group_arn      = module.alb.target_group_arn

  user_data = templatefile("${path.module}/../../app/user-data.sh.tftpl", {
    app_code    = file("${path.module}/../../app/app.py")
    secret_name = module.rds.secret_name
    region      = var.region
    app_version = "v1"
  })

  depends_on = [module.vpc, module.rds]
}

output "alb_url" {
  value = "http://${module.alb.alb_dns_name}"
}
module "monitoring" {
  source = "../../modules/monitoring"

  name           = "logitrack-${var.environment}"
  alert_email    = var.alert_email
  asg_name       = module.asg.asg_name
  alb_arn_suffix = module.alb.alb_arn_suffix
  tg_arn_suffix  = module.alb.tg_arn_suffix
  db_identifier  = module.rds.db_identifier
  region         = var.region
}