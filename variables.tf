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

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets (for NAT Gateway)"
  type        = list(string)
  default     = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
}

variable "container_image" {
  description = "Container image for ECS service"
  type        = string
  default     = "nginx:latest"
}

variable "container_port" {
  description = "Port on which the container listens"
  type        = number
  default     = 80
}

variable "desired_count" {
  description = "Desired number of ECS tasks"
  type        = number
  default     = 2
}

variable "cpu" {
  description = "CPU units for ECS task"
  type        = number
  default     = 256
}

variable "memory" {
  description = "Memory in MB for ECS task"
  type        = number
  default     = 512
}

# Route53 variables (optional)
variable "route53_zone_id" {
  description = "Route53 hosted zone ID for custom domain (leave empty to use ALB DNS name directly)"
  type        = string
  default     = ""
}

variable "subdomain_name" {
  description = "Subdomain name for the application (e.g., 'polaris' for polaris.yourdomain.com)"
  type        = string
  default     = "polaris-catalog"
}

variable "domain_name" {
  description = "Domain name for Route53 hosted zone (only needed if creating new hosted zone)"
  type        = string
  default     = ""
}

# Polaris-specific variables
variable "polaris_image" {
  description = "Docker image for Apache Polaris"
  type        = string
  default     = "apache/polaris:latest"
}

variable "polaris_port" {
  description = "Port on which Polaris listens"
  type        = number
  default     = 8181
}

variable "polaris_desired_count" {
  description = "Desired number of Polaris ECS tasks"
  type        = number
  default     = 2
}

variable "polaris_cpu" {
  description = "CPU units for Polaris ECS task"
  type        = number
  default     = 512
}

variable "polaris_memory" {
  description = "Memory in MB for Polaris ECS task"
  type        = number
  default     = 1024
}

# Polaris Admin UI variables
variable "polaris_admin_image" {
  description = "Docker image for Apache Polaris Admin UI"
  type        = string
  default     = "apache/polaris:latest"
}

variable "polaris_admin_port" {
  description = "Port on which Polaris Admin UI listens"
  type        = number
  default     = 8080
}

variable "polaris_admin_desired_count" {
  description = "Desired number of Polaris Admin ECS tasks"
  type        = number
  default     = 1
}

variable "polaris_admin_cpu" {
  description = "CPU units for Polaris Admin ECS task"
  type        = number
  default     = 256
}

variable "polaris_admin_memory" {
  description = "Memory in MB for Polaris Admin ECS task"
  type        = number
  default     = 512
}