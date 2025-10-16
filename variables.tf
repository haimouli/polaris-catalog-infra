# Simplified Variables for UI-only deployment

variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "polaris-catalog"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Availability zones to use"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
}

# UI Service Variables
variable "polaris_ui_image" {
  description = "Docker image for UI"
  type        = string
  default     = "polaris-catalog-ui:latest"
}

variable "polaris_ui_port" {
  description = "Port on which UI listens"
  type        = number
  default     = 80
}

variable "polaris_ui_desired_count" {
  description = "Desired number of UI ECS tasks"
  type        = number
  default     = 2
}

variable "polaris_ui_cpu" {
  description = "CPU units for UI ECS task"
  type        = string
  default     = "256"
}

variable "polaris_ui_memory" {
  description = "Memory in MB for UI ECS task"
  type        = string
  default     = "512"
}

# Security Configuration
variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to access the ALB"
  type        = list(string)
  default     = ["0.0.0.0/0"] # Restrict this to your IP
}
