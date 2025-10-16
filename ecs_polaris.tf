# ECS Task Definition for Polaris Backend
resource "aws_ecs_task_definition" "polaris" {
  family                   = "${var.project_name}-polaris-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "512"
  memory                   = "1024"
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
  task_role_arn            = aws_iam_role.ecs_task_role.arn

  container_definitions = jsonencode([
    {
      name  = "${var.project_name}-polaris-container"
      image = "apache/polaris:latest"

      portMappings = [
        {
          containerPort = 8181
          protocol      = "tcp"
        },
        {
          containerPort = 8182
          protocol      = "tcp"
        }
      ]

      environment = [
        {
          name  = "AWS_REGION"
          value = "us-east-1"
        },
        {
          name  = "QUARKUS_SECURITY_USERS_EMBEDDED_ENABLED"
          value = "true"
        },
        {
          name  = "POLARIS_BOOTSTRAP_CREDENTIALS"
          value = "POLARIS,root,secret"
        },
        {
          name  = "QUARKUS_SECURITY_USERS_EMBEDDED_ROLES_ROOT"
          value = "admin"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.ecs.name
          "awslogs-region"        = data.aws_region.current.name
          "awslogs-stream-prefix" = "polaris"
        }
      }

      essential = true
    }
  ])

  tags = {
    Name = "${var.project_name}-polaris-task-definition"
  }
}

# ECS Service for Polaris
resource "aws_ecs_service" "polaris" {
  name            = "${var.project_name}-polaris-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.polaris.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = aws_subnet.public[*].id
    security_groups  = [aws_security_group.ecs_tasks.id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.polaris.arn
    container_name   = "${var.project_name}-polaris-container"
    container_port   = 8181
  }

  service_registries {
    registry_arn = aws_service_discovery_service.polaris.arn
  }

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  deployment_maximum_percent         = 200
  deployment_minimum_healthy_percent = 100

  depends_on = [
    aws_lb_listener.polaris,
    aws_lb_target_group.polaris
  ]

  tags = {
    Name = "${var.project_name}-polaris-service"
  }
}

# ALB Target Group for Polaris
resource "aws_lb_target_group" "polaris" {
  name        = "${var.project_name}-polaris-tg"
  port        = 8181
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "ip"

  health_check {
    enabled             = true
    healthy_threshold   = 2
    interval            = 30
    matcher             = "200,404"
    path                = "/"
    port                = "8181"
    protocol            = "HTTP"
    timeout             = 5
    unhealthy_threshold = 2
  }

  tags = {
    Name = "${var.project_name}-polaris-target-group"
  }
}

# ALB Listener for Polaris (port 8181)
resource "aws_lb_listener" "polaris" {
  load_balancer_arn = aws_lb.alb.arn
  port              = "8181"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.polaris.arn
  }

  tags = {
    Name = "${var.project_name}-polaris-alb-listener"
  }
}
