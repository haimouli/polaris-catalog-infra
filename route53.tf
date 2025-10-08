# Route53 Hosted Zone (optional - only if you own a domain)
# Uncomment this if you have a domain you want to use
# resource "aws_route53_zone" "main" {
#   name = var.domain_name
#   
#   tags = {
#     Name = "${var.project_name}-hosted-zone"
#   }
# }

# Route53 Record pointing to ALB
# This creates a DNS alias record that points to the ALB
resource "aws_route53_record" "alb" {
  # Only create this record if a Route53 zone ID is provided
  count = var.route53_zone_id != "" ? 1 : 0
  
  zone_id = var.route53_zone_id
  name    = var.subdomain_name
  type    = "A"

  alias {
    name                   = aws_lb.alb.dns_name
    zone_id                = aws_lb.alb.zone_id
    evaluate_target_health = true
  }

  depends_on = [aws_lb.alb]
}