
# Terraform AWS Flask Application with Application Load Balancer

Production-grade Infrastructure as Code (IaC) project deploying a Flask web application on AWS EC2 with Application Load Balancer, using Terraform modules and best practices.

## 🏗️ Architecture Overview

This project deploys a highly available Flask application infrastructure on AWS with the following components:

- **VPC**: Custom VPC with public and private subnets across 2 Availability Zones
- **EC2 Instance**: Flask application running on a custom AMI in a private subnet
- **Application Load Balancer**: Public-facing ALB distributing traffic to EC2 instances
- **NAT Gateway**: Enables outbound internet access for private subnet resources
- **Security Groups**: Layered security controlling inbound/outbound traffic
- **Remote State Management**: S3 backend with DynamoDB state locking

## 📁 Project Structure

Before you begin, familiarize yourself with the project structure. This modular organization separates concerns and makes the infrastructure easier to manage:

```
terraform-aws-flask-alb/
├── backend-setup/          # S3 + DynamoDB for remote state (deploy first)
│   ├── main.tf            # Backend infrastructure resources
│   ├── variables.tf       # Backend configuration variables
│   └── outputs.tf         # S3 bucket and DynamoDB table outputs
├── modules/               # Reusable infrastructure modules
│   ├── vpc/              # Network infrastructure module
│   │   ├── main.tf       # VPC, subnets, IGW, NAT Gateway
│   │   ├── variables.tf  # VPC configuration inputs
│   │   └── outputs.tf    # VPC and subnet IDs
│   ├── security/         # Security groups module
│   │   ├── main.tf       # ALB and EC2 security groups
│   │   ├── variables.tf  # Security configuration inputs
│   │   └── outputs.tf    # Security group IDs
│   ├── compute/          # EC2 instances module
│   │   ├── main.tf       # EC2 instance configuration
│   │   ├── variables.tf  # Compute configuration inputs
│   │   └── outputs.tf    # Instance IDs and IPs
│   └── alb/              # Application Load Balancer module
│       ├── main.tf       # ALB, target group, listeners
│       ├── variables.tf  # ALB configuration inputs
│       └── outputs.tf    # ALB DNS and ARN
├── main.tf               # Root module - orchestrates all modules
├── variables.tf          # Root-level input variables
├── outputs.tf            # Root-level outputs (ALB DNS, VPC ID, etc.)
├── terraform.tfvars      # Your specific values (NOT COMMITTED)
├── .gitignore            # Protects sensitive files from Git
└── README.md             # This documentation file
```

**Key Points:**
- **backend-setup/**: Must be deployed **first** to create S3 and DynamoDB for state management
- **modules/**: Contains reusable, self-contained infrastructure components
- **Root directory**: Orchestrates all modules and defines the complete infrastructure
- **terraform.tfvars**: Contains your personal configuration (never commit this!)

## 📋 Prerequisites

Before deploying this infrastructure, ensure you have:

- **AWS CLI** configured with appropriate credentials
- **Terraform** v1.0+ installed
- **SSH Key Pair** for EC2 instance access (create via AWS Console or CLI)
- **Custom AMI** with Flask application pre-installed (see AMI Creation section below)
- **AWS Account** with permissions to create VPC, EC2, ALB, S3, and DynamoDB resources

## 🚀 Deployment Instructions

### Step 1: Clone the Repository

```bash
git clone https://github.com/gasper-anjanoh-dev/terraform-aws-flask-alb.git
cd terraform-aws-flask-alb
```

### Step 2: Create Your Custom AMI

Before deploying, you need to create a custom AMI with your Flask application:

1. Launch a temporary EC2 instance (Amazon Linux 2023)
2. Install Flask and configure your application
3. Create an AMI from the configured instance
4. Note the AMI ID for use in terraform.tfvars

**Example Flask setup on EC2:**
```bash
# Install Python and Flask
sudo yum update -y
sudo yum install python3 python3-pip -y
pip3 install flask

# Create your Flask application
# Configure it to run on port 80
# Test that it works

# Create AMI from AWS Console or CLI
```

### Step 3: Configure Backend (First Time Only)

**Important:** The backend infrastructure must be created before deploying the main infrastructure.

```bash
# Navigate to backend-setup directory
cd backend-setup

# Initialize Terraform
terraform init

# Review the backend resources that will be created
terraform plan

# Create S3 bucket and DynamoDB table
terraform apply

# Return to project root
cd ..
```

This creates:
- **S3 bucket** for Terraform state storage with encryption
- **DynamoDB table** for state locking to prevent concurrent modifications

### Step 4: Configure Variables

Create a `terraform.tfvars` file in the **root directory** with your specific values:

```hcl
project_name = "your-project-name"           # Choose your project name
environment  = "dev"                          # dev, staging, or prod
aws_region   = "us-west-2"                   # Your preferred AWS region
my_ip        = "YOUR_IP_ADDRESS/32"          # Your public IP (find at https://checkip.amazonaws.com)
ami_id       = "ami-xxxxxxxxxxxxxxxxx"       # Your custom Flask AMI ID
key_name     = "your-key-pair-name"          # Your SSH key pair name (without .pem)
```

**Important:** Never commit `terraform.tfvars` to version control as it contains sensitive information.

### Step 5: Deploy Infrastructure

Now deploy the main infrastructure from the **root directory**:

```bash
# Initialize Terraform (downloads providers and modules)
terraform init

# Validate configuration syntax
terraform validate

# Preview changes
terraform plan

# Deploy infrastructure
terraform apply
```

Review the plan carefully and type `yes` to confirm deployment.

### Step 6: Access Your Application

After successful deployment, Terraform will output the ALB DNS name:

```bash
terraform output alb_dns_name
```

Access your Flask application at: `http://<alb-dns-name>`

## 📦 Module Descriptions

### VPC Module (`modules/vpc/`)
Creates network infrastructure including:
- VPC with custom CIDR block (10.0.0.0/16)
- Public subnets (2 AZs) for ALB
- Private subnets (2 AZs) for EC2 instances
- Internet Gateway for public subnet internet access
- NAT Gateway for private subnet outbound access
- Route tables and associations

### Security Module (`modules/security/`)
Configures security groups:
- **ALB Security Group**: Allows HTTP (80) and HTTPS (443) inbound from your IP
- **EC2 Security Group**: Allows traffic from ALB on Flask port and SSH from your IP

### Compute Module (`modules/compute/`)
Deploys EC2 infrastructure:
- EC2 instance with custom Flask AMI
- Instance profile and IAM roles
- Deployed in private subnet for security

### ALB Module (`modules/alb/`)
Sets up Application Load Balancer:
- Public-facing ALB in public subnets
- Target group for EC2 instances
- Health checks configuration (port 80, path /)
- Listener rules for HTTP traffic

## 📊 Outputs

After deployment, the following outputs are available:

| Output | Description |
|--------|-------------|
| `vpc_id` | VPC identifier |
| `alb_dns_name` | ALB DNS endpoint for accessing the application |
| `alb_endpoint` | Full HTTP URL to access your application |
| `instance_id` | EC2 instance identifier |
| `instance_private_ip` | Private IP address of EC2 instance |

View outputs:
```bash
terraform output
```

## 🧪 Testing Instructions

### 1. Verify ALB Health
```bash
curl http://<alb-dns-name>
```

### 2. Check Target Group Health
```bash
aws elbv2 describe-target-health \
  --target-group-arn <your-target-group-arn> \
  --region <your-region>
```

### 3. SSH to EC2 Instance (if needed)
```bash
# Note: EC2 is in private subnet, requires bastion host or Session Manager
aws ssm start-session --target <instance-id>
```

## 🧹 Cleanup Instructions

To destroy all infrastructure and avoid ongoing AWS charges:

```bash
# Destroy main infrastructure
terraform destroy
```

Type `yes` to confirm destruction.

**Note**: This will delete all resources except the S3 backend bucket (which contains state files). To delete the backend:

```bash
cd backend-setup
terraform destroy
```

## 🔒 Security Considerations

- SSH access is restricted to your IP address only (configured in terraform.tfvars)
- EC2 instances are deployed in private subnets with no direct internet access
- Security groups follow principle of least privilege
- ALB access can be restricted to specific IP ranges
- State files are stored in S3 with encryption
- **Never commit sensitive files**: terraform.tfvars, *.tfstate, *.pem keys
- Consider using AWS Secrets Manager for production deployments

## 🎯 Future Enhancements

- [ ] Implement Auto Scaling Group for high availability
- [ ] Add HTTPS support with ACM certificate
- [ ] Implement CloudWatch monitoring and alarms
- [ ] Add CI/CD pipeline with GitHub Actions
- [ ] Multi-environment support (dev, staging, prod)
- [ ] Implement AWS WAF for additional security
- [ ] Add RDS database backend
- [ ] Implement blue-green deployment strategy

## 📝 License

This project is open source and available under the MIT License.

## 👤 Author

**Gasper**
- GitHub: [@gasper-anjanoh-dev](https://github.com/gasper-anjanoh-dev)

## 🙏 Acknowledgments

Built as part of learning Infrastructure as Code best practices with Terraform and AWS.

---

## 📸 Screenshots

*Add screenshots of your deployed infrastructure here to help users understand the expected outcome*

