# modules/compute/main.tf

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Data source to get the custom AMI
data "aws_ami" "flask_app" {
  most_recent = true
  owners      = ["self"]

  filter {
    name   = "name"
    values = ["gasper-flask-app-ami"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

# EC2 instance in private subnet
resource "aws_instance" "app_server" {
  ami                    = data.aws_ami.flask_app.id
  instance_type          = var.instance_type
  subnet_id              = var.private_subnet_id
  vpc_security_group_ids = [var.security_group_id]
  key_name               = var.key_name

  # No user_data needed - application is pre-configured in AMI!

  tags = {
    Name        = "${var.project_name}-app-server-${var.environment}"
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}
