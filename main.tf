
# main.tf - Root configuration that orchestrates all modules

terraform {
  required_version = ">= 1.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Backend configuration for remote state
  backend "s3" {
    bucket         = "gasper-terraform-project-terraform-state-dev"
    key            = "terraform.tfstate"
    region         = "us-west-2"
    dynamodb_table = "gasper-terraform-project-terraform-locks-dev"
    encrypt        = true
  }
}

# AWS Provider configuration
provider "aws" {
  region = var.aws_region
}

# VPC Module - Creates network infrastructure
module "vpc" {
  source = "./modules/vpc"

  project_name         = var.project_name
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}

# Security Module - Creates security groups
module "security" {
  source = "./modules/security"

  project_name = var.project_name
  environment  = var.environment
  vpc_id       = module.vpc.vpc_id
  my_ip        = var.my_ip
}

# Compute Module - Creates EC2 instance with custom AMI
module "compute" {
  source = "./modules/compute"

  project_name       = var.project_name
  environment        = var.environment
  instance_type      = var.instance_type
  private_subnet_id  = module.vpc.private_subnet_ids[0]
  security_group_id  = module.security.ec2_security_group_id
  key_name           = var.key_name
}

# ALB Module - Creates Application Load Balancer
module "alb" {
  source = "./modules/alb"

  project_name          = var.project_name
  environment           = var.environment
  vpc_id                = module.vpc.vpc_id
  public_subnet_ids     = module.vpc.public_subnet_ids
  alb_security_group_id = module.security.alb_security_group_id
  instance_id           = module.compute.instance_id
}