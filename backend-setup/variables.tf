variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-west-2"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "gasper-terraform-project"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}
