# ECS Cluster
resource "aws_ecs_cluster" "main" {
  name = "${var.project_name}-cluster"

  configuration {
    execute_command_configuration {
      logging = "OVERRIDE"
      log_configuration {
        cloud_watch_log_group_name = aws_cloudwatch_log_group.ecs.name
      }
    }
  }

  setting {
    name  = "containerInsights"
    value = "enabled"
  }

  tags = {
    Name = "${var.project_name}-cluster"
  }
}

# ECS Cluster Capacity Providers
resource "aws_ecs_cluster_capacity_providers" "main" {
  cluster_name = aws_ecs_cluster.main.name

  capacity_providers = ["FARGATE", "FARGATE_SPOT"]

  default_capacity_provider_strategy {
    base              = 1
    weight            = 100
    capacity_provider = "FARGATE"
  }
}

# CloudWatch Log Group for ECS
resource "aws_cloudwatch_log_group" "ecs" {
  name              = "/ecs/${var.project_name}"
  retention_in_days = 30

  tags = {
    Name = "${var.project_name}-ecs-logs"
  }
}

# IAM Role for ECS Task Execution
resource "aws_iam_role" "ecs_task_execution_role" {
  name = "${var.project_name}-ecs-task-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-ecs-task-execution-role"
  }
}

# Attach policy to ECS Task Execution Role
resource "aws_iam_role_policy_attachment" "ecs_task_execution_role" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# IAM Role for ECS Task
resource "aws_iam_role" "ecs_task_role" {
  name = "${var.project_name}-ecs-task-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-ecs-task-role"
  }
}

# ECS Task Definition
resource "aws_ecs_task_definition" "main" {
  family                   = "${var.project_name}-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
  task_role_arn           = aws_iam_role.ecs_task_role.arn

  container_definitions = jsonencode([
    {
      name      = "${var.project_name}-container"
      image     = var.container_image
      essential = true

      portMappings = [
        {
          containerPort = var.container_port
          hostPort      = var.container_port
          protocol      = "tcp"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.ecs.name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = "ecs"
        }
      }

      environment = [
        {
          name  = "ENV"
          value = var.environment
        }
      ]
    }
  ])

  tags = {
    Name = "${var.project_name}-task-definition"
  }
}

# ECS Service
resource "aws_ecs_service" "main" {
  name            = "${var.project_name}-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.main.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  network_configuration {
    security_groups  = [aws_security_group.ecs_tasks.id]
    subnets          = aws_subnet.private[*].id
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.alb.arn
    container_name   = "${var.project_name}-container"
    container_port   = var.container_port
  }

  depends_on = [aws_lb_listener.alb]

  tags = {
    Name = "${var.project_name}-service"
  }
}

# Polaris Task Definition
resource "aws_ecs_task_definition" "polaris" {
  family                   = "${var.project_name}-polaris-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.polaris_cpu
  memory                   = var.polaris_memory
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
  task_role_arn           = aws_iam_role.ecs_task_role.arn

  container_definitions = jsonencode([
    {
      name  = "${var.project_name}-polaris-container"
      image = var.polaris_image
      
      command = ["server"]
      
      portMappings = [
        {
          containerPort = var.polaris_port
          protocol      = "tcp"
        }
      ]

      environment = [
        {
          name  = "POLARIS_HOST"
          value = "0.0.0.0"
        },
        {
          name  = "POLARIS_PORT"
          value = tostring(var.polaris_port)
        },
        {
          name  = "POLARIS_PERSISTENCE_TYPE"
          value = "in-memory"
        },
        {
          name  = "POLARIS_ROOT_PRINCIPAL_PASSWORD"
          value = "polaris123"
        },
        {
          name  = "AWS_REGION"
          value = var.aws_region
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.ecs.name
          "awslogs-region"        = var.aws_region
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

# Polaris ECS Service
resource "aws_ecs_service" "polaris" {
  name            = "${var.project_name}-polaris-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.polaris.arn
  desired_count   = var.polaris_desired_count
  launch_type     = "FARGATE"

  network_configuration {
    security_groups  = [aws_security_group.ecs_tasks.id]
    subnets          = aws_subnet.private[*].id
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.polaris.arn
    container_name   = "${var.project_name}-polaris-container"
    container_port   = var.polaris_port
  }

  depends_on = [aws_lb_listener.polaris]

  tags = {
    Name = "${var.project_name}-polaris-service"
  }
}

# Polaris Admin Task Definition
resource "aws_ecs_task_definition" "polaris_admin" {
  family                   = "${var.project_name}-polaris-admin-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.polaris_admin_cpu
  memory                   = var.polaris_admin_memory
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
  task_role_arn           = aws_iam_role.ecs_task_role.arn

  container_definitions = jsonencode([
    {
      name  = "${var.project_name}-polaris-admin-container"
      image = var.polaris_admin_image
      
      portMappings = [
        {
          containerPort = var.polaris_admin_port
          protocol      = "tcp"
        }
      ]

      environment = [
        {
          name  = "POLARIS_HOST"
          value = "0.0.0.0"
        },
        {
          name  = "POLARIS_PORT"
          value = tostring(var.polaris_admin_port)
        },
        {
          name  = "POLARIS_MODE"
          value = "admin"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.ecs.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "polaris-admin"
        }
      }

      essential = true
    }
  ])

  tags = {
    Name = "${var.project_name}-polaris-admin-task-definition"
  }
}

# Polaris Admin ECS Service
resource "aws_ecs_service" "polaris_admin" {
  name            = "${var.project_name}-polaris-admin-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.polaris_admin.arn
  desired_count   = var.polaris_admin_desired_count
  launch_type     = "FARGATE"

  network_configuration {
    security_groups  = [aws_security_group.ecs_tasks.id]
    subnets          = aws_subnet.private[*].id
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.polaris_admin.arn
    container_name   = "${var.project_name}-polaris-admin-container"
    container_port   = var.polaris_admin_port
  }

  depends_on = [aws_lb_listener.polaris_admin]

  tags = {
    Name = "${var.project_name}-polaris-admin-service"
  }
}