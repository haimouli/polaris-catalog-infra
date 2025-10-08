output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = aws_subnet.private[*].id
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

output "ecs_service_name" {
  description = "Name of the ECS service"
  value       = aws_ecs_service.main.name
}

output "polaris_service_name" {
  description = "Name of the Polaris ECS service"
  value       = aws_ecs_service.polaris.name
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
  description = "URL to access the application"
  value       = var.route53_zone_id != "" ? "http://${var.subdomain_name}.${var.domain_name}" : "http://${aws_lb.alb.dns_name}"
}

output "polaris_url" {
  description = "URL to access Polaris API"
  value       = var.route53_zone_id != "" ? "http://${var.subdomain_name}.${var.domain_name}:8080" : "http://${aws_lb.alb.dns_name}:8080"
}

output "polaris_api_url" {
  description = "URL to access Polaris API via path routing"
  value       = var.route53_zone_id != "" ? "http://${var.subdomain_name}.${var.domain_name}/api" : "http://${aws_lb.alb.dns_name}/api"
}

output "route53_configured" {
  description = "Whether Route53 custom domain is configured"
  value       = var.route53_zone_id != "" ? true : false
}

output "security_group_ecs_id" {
  description = "ID of the ECS security group"
  value       = aws_security_group.ecs_tasks.id
}

output "security_group_alb_id" {
  description = "ID of the ALB security group"
  value       = aws_security_group.alb.id
}

# Polaris Admin Outputs
output "polaris_admin_service_name" {
  description = "Name of the Polaris Admin ECS service"
  value       = aws_ecs_service.polaris_admin.name
}

output "polaris_admin_url" {
  description = "URL to access Polaris Admin UI directly"
  value       = "http://${aws_lb.alb.dns_name}:9090"
}

output "polaris_admin_console_url" {
  description = "URL to access Polaris Admin via console path"
  value       = "http://${aws_lb.alb.dns_name}/admin"
}