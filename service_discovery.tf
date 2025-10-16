# AWS Cloud Map Service Discovery

# Create a private DNS namespace for service discovery
resource "aws_service_discovery_private_dns_namespace" "polaris" {
  name        = "polaris.local"
  description = "Private DNS namespace for Polaris services"
  vpc         = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-service-discovery"
  }
}

# Service discovery service for Polaris backend
resource "aws_service_discovery_service" "polaris" {
  name = "polaris"

  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.polaris.id

    dns_records {
      ttl  = 10
      type = "A"
    }

    routing_policy = "MULTIVALUE"
  }

  health_check_custom_config {
    failure_threshold = 1
  }

  tags = {
    Name = "${var.project_name}-polaris-service-discovery"
  }
}
