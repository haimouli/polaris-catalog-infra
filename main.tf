# Main Terraform configuration file
# This file includes the main configuration and any additional resources

# Data sources
data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

# Local values
locals {
  account_id = data.aws_caller_identity.current.account_id
  region     = data.aws_region.current.name
  
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
    Region      = var.aws_region
  }
}

# Random suffix for unique resource names
resource "random_id" "suffix" {
  byte_length = 4
}