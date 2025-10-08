# Terraform variables for Polaris Catalog deployment
# AWS Configuration
aws_region = "us-east-1"
environment = "dev"
project_name = "polaris-catalog"

# VPC Configuration
vpc_cidr = "10.0.0.0/16"
availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
private_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
public_subnet_cidrs = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]

# ECS Configuration - using nginx for initial deployment
container_image = "nginx:latest"
container_port = 80
desired_count = 2
cpu = 256
memory = 512