# Terraform variables for Polaris Catalog deployment
# AWS Configuration
aws_region   = "us-east-1"
environment  = "dev"
project_name = "polaris-catalog"

# VPC Configuration
vpc_cidr             = "10.0.0.0/16"
availability_zones   = ["us-east-1a", "us-east-1b", "us-east-1c"]
private_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
public_subnet_cidrs  = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]

# ECS Configuration - using nginx for initial deployment
container_image = "nginx:latest"
container_port  = 80
desired_count   = 2
cpu             = 256
memory          = 512

# Apache Polaris Configuration
polaris_image         = "605618833247.dkr.ecr.us-east-1.amazonaws.com/polaris-catalog/polaris:1.1.0-incubating-SNAPSHOT"
polaris_port          = 8181
polaris_desired_count = 2
polaris_cpu           = 512
polaris_memory        = 1024

# Apache Polaris Admin UI Configuration
polaris_admin_image         = "605618833247.dkr.ecr.us-east-1.amazonaws.com/polaris-catalog/polaris:1.1.0-incubating-SNAPSHOT"
polaris_admin_port          = 8080
polaris_admin_desired_count = 1
polaris_admin_cpu           = 256
polaris_admin_memory        = 512

# Polaris React UI Configuration
polaris_ui_image         = "605618833247.dkr.ecr.us-east-1.amazonaws.com/polaris-catalog-ui:latest"
polaris_ui_port          = 80
polaris_ui_desired_count = 2

# Aurora PostgreSQL Serverless v2 Configuration
db_name                  = "polaris"
db_username              = "polaris_admin"
aurora_engine_version    = "15.4"
aurora_min_capacity      = 0.5 # 0.5 ACU = 1 GB RAM (smallest/cheapest)
aurora_max_capacity      = 2   # 2 ACU = 4 GB RAM (scales up automatically)
aurora_instance_count    = 1   # 1 for dev, 2+ for prod HA
db_backup_retention_days = 7   # 7 days backup retention

# Security Configuration
# Restrict access to your IP address only (more secure than 0.0.0.0/0)
allowed_cidr_blocks = ["72.73.252.152/32"] # Your current public IP address