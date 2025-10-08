# Application Load Balancer
resource "aws_lb" "alb" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = aws_subnet.public[*].id

  enable_deletion_protection = false

  tags = {
    Name = "${var.project_name}-alb"
  }
}

# ALB Target Group
resource "aws_lb_target_group" "alb" {
  name        = "${var.project_name}-alb-tg"
  port        = var.container_port
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "ip"

  health_check {
    enabled             = true
    healthy_threshold   = 2
    interval            = 30
    matcher             = "200"
    path                = "/"
    port                = "traffic-port"
    protocol            = "HTTP"
    timeout             = 5
    unhealthy_threshold = 2
  }

  tags = {
    Name = "${var.project_name}-alb-target-group"
  }
}

# Polaris Target Group
resource "aws_lb_target_group" "polaris" {
  name        = "${var.project_name}-polaris-tg"
  port        = var.polaris_port
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "ip"

  health_check {
    enabled             = true
    healthy_threshold   = 2
    interval            = 30
    matcher             = "200,404"
    path                = "/"
    port                = "traffic-port"
    protocol            = "HTTP"
    timeout             = 5
    unhealthy_threshold = 2
  }

  tags = {
    Name = "${var.project_name}-polaris-target-group"
  }
}

# ALB Listener
resource "aws_lb_listener" "alb" {
  load_balancer_arn = aws_lb.alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.alb.arn
  }

  tags = {
    Name = "${var.project_name}-alb-listener"
  }
}

# ALB Listener for Polaris (Port 8080)
resource "aws_lb_listener" "polaris" {
  load_balancer_arn = aws_lb.alb.arn
  port              = "8080"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.polaris.arn
  }

  tags = {
    Name = "${var.project_name}-polaris-listener"
  }
}

# ALB Listener Rule for Polaris API paths
resource "aws_lb_listener_rule" "polaris_api" {
  listener_arn = aws_lb_listener.alb.arn
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.polaris.arn
  }

  condition {
    path_pattern {
      values = [
        "/api/*",
        "/management/*",
        "/v1/*"
      ]
    }
  }

  tags = {
    Name = "${var.project_name}-polaris-api-rule"
  }
}

# Polaris Admin Target Group
resource "aws_lb_target_group" "polaris_admin" {
  name        = "${var.project_name}-polaris-admin-tg"
  port        = var.polaris_admin_port
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "ip"

  health_check {
    enabled             = true
    healthy_threshold   = 2
    interval            = 30
    matcher             = "200,404"
    path                = "/"
    port                = "traffic-port"
    protocol            = "HTTP"
    timeout             = 5
    unhealthy_threshold = 2
  }

  tags = {
    Name = "${var.project_name}-polaris-admin-target-group"
  }
}

# ALB Listener for Polaris Admin (Port 9090)
resource "aws_lb_listener" "polaris_admin" {
  load_balancer_arn = aws_lb.alb.arn
  port              = "9090"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.polaris_admin.arn
  }

  tags = {
    Name = "${var.project_name}-polaris-admin-listener"
  }
}

# ALB Listener Rule for Polaris Admin paths on main listener
resource "aws_lb_listener_rule" "polaris_admin_paths" {
  listener_arn = aws_lb_listener.alb.arn
  priority     = 200

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.polaris_admin.arn
  }

  condition {
    path_pattern {
      values = [
        "/admin/*",
        "/ui/*",
        "/console/*"
      ]
    }
  }

  tags = {
    Name = "${var.project_name}-polaris-admin-paths-rule"
  }
}