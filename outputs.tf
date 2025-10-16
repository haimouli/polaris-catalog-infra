# Simplified Outputs for UI-only deployment

output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = aws_subnet.public[*].id
}

output "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  value       = aws_ecs_cluster.main.name
}

output "ecs_cluster_arn" {
  description = "ARN of the ECS cluster"
  value       = aws_ecs_cluster.main.arn
}

output "ui_service_name" {
  description = "Name of the UI ECS service"
  value       = aws_ecs_service.polaris_ui.name
}

output "polaris_service_name" {
  description = "Name of the Polaris ECS service"
  value       = aws_ecs_service.polaris.name
}

output "polaris_url" {
  description = "URL to access the Polaris API"
  value       = "http://${aws_lb.alb.dns_name}:8181"
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.alb.dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = aws_lb.alb.zone_id
}

output "application_url" {
  description = "URL to access the UI application"
  value       = "http://${aws_lb.alb.dns_name}"
}

output "security_group_ecs_id" {
  description = "ID of the ECS security group"
  value       = aws_security_group.ecs_tasks.id
}

output "security_group_alb_id" {
  description = "ID of the ALB security group"
  value       = aws_security_group.alb.id
}

# =============================================================================
# S3 Bucket Outputs
# =============================================================================

output "iceberg_warehouse_bucket_name" {
  description = "Name of the Iceberg warehouse S3 bucket"
  value       = aws_s3_bucket.iceberg_warehouse.id
}

output "iceberg_warehouse_bucket_arn" {
  description = "ARN of the Iceberg warehouse S3 bucket"
  value       = aws_s3_bucket.iceberg_warehouse.arn
}

output "staging_bucket_name" {
  description = "Name of the staging S3 bucket"
  value       = aws_s3_bucket.staging.id
}

output "staging_bucket_arn" {
  description = "ARN of the staging S3 bucket"
  value       = aws_s3_bucket.staging.arn
}

output "logs_bucket_name" {
  description = "Name of the logs S3 bucket"
  value       = aws_s3_bucket.logs.id
}

output "logs_bucket_arn" {
  description = "ARN of the logs S3 bucket"
  value       = aws_s3_bucket.logs.arn
}

output "s3_buckets_summary" {
  description = "Summary of all S3 buckets"
  value = {
    warehouse = aws_s3_bucket.iceberg_warehouse.id
    staging   = aws_s3_bucket.staging.id
    logs      = aws_s3_bucket.logs.id
  }
}
