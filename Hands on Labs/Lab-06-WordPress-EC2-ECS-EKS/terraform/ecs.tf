# -----------------------------------------------------------------------------
# Platform 2: Amazon ECS on AWS Fargate. Two tasks behind a load balancer. You own the task definition.
# -----------------------------------------------------------------------------

resource "aws_security_group" "alb" {
  name_prefix = "${var.name}-alb-"
  description = "HTTP from the internet"
  vpc_id      = aws_vpc.this.id
  ingress {
    protocol    = "tcp"
    from_port   = 80
    to_port     = 80
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "ecs_task" {
  name_prefix = "${var.name}-task-"
  description = "HTTP from the load balancer only"
  vpc_id      = aws_vpc.this.id
  ingress {
    protocol        = "tcp"
    from_port       = 80
    to_port         = 80
    security_groups = [aws_security_group.alb.id]
  }
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_lb" "ecs" {
  name               = "${var.name}-ecs"
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = aws_subnet.public[*].id
  depends_on         = [aws_internet_gateway.this]
}

resource "aws_lb_target_group" "ecs" {
  name                 = "${var.name}-ecs"
  vpc_id               = aws_vpc.this.id
  target_type          = "ip" # each Fargate task has its own address
  protocol             = "HTTP"
  port                 = 80
  deregistration_delay = 30
  health_check {
    path = "/wp-includes/images/w-logo-blue.png" # a static file: a database problem must not make ECS replace healthy tasks
  }
}

resource "aws_lb_listener" "ecs" {
  load_balancer_arn = aws_lb.ecs.arn
  protocol          = "HTTP"
  port              = 80
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.ecs.arn
  }
}

resource "aws_cloudwatch_log_group" "ecs" {
  name_prefix       = "/${var.name}/ecs-"
  retention_in_days = 7
}

# Used by ECS itself: pull the image, write logs, read the secret
resource "aws_iam_role" "ecs_execution" {
  name_prefix = "${var.name}-exec-"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "ecs-tasks.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_execution" {
  role       = aws_iam_role.ecs_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role_policy" "ecs_secret" {
  name = "ReadDbSecret"
  role = aws_iam_role.ecs_execution.id
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "secretsmanager:GetSecretValue", Resource = aws_secretsmanager_secret.this["db"].arn }]
  })
}

resource "aws_ecs_cluster" "this" {
  name = var.name
}

resource "aws_ecs_task_definition" "wordpress" {
  family                   = var.name
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 512
  memory                   = 1024
  execution_role_arn       = aws_iam_role.ecs_execution.arn
  volume {
    name = "wp-content"
    efs_volume_configuration {
      file_system_id     = aws_efs_file_system.this.id
      transit_encryption = "ENABLED"
      authorization_config {
        access_point_id = aws_efs_access_point.this.id
      }
    }
  }
  container_definitions = jsonencode([{
    name         = "wordpress"
    image        = var.image
    essential    = true
    portMappings = [{ containerPort = 80 }]
    mountPoints  = [{ sourceVolume = "wp-content", containerPath = "/var/www/html/wp-content" }]
    secrets      = [{ name = "WORDPRESS_DB_PASSWORD", valueFrom = "${aws_secretsmanager_secret.this["db"].arn}:password::" }]
    environment = [for key, val in merge(local.wordpress_salts, {
      PLATFORM               = "Amazon ECS on AWS Fargate"
      WORDPRESS_DB_HOST      = aws_db_instance.this.address
      WORDPRESS_DB_NAME      = "wordpress"
      WORDPRESS_DB_USER      = "wordpress"
      WORDPRESS_CONFIG_EXTRA = local.wordpress_config_extra
    }) : { name = key, value = val }]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = aws_cloudwatch_log_group.ecs.name
        awslogs-region        = var.region
        awslogs-stream-prefix = "wordpress"
      }
    }
  }])
}

resource "aws_ecs_service" "wordpress" {
  name                               = "wordpress"
  cluster                            = aws_ecs_cluster.this.id
  task_definition                    = aws_ecs_task_definition.wordpress.arn
  launch_type                        = "FARGATE"
  desired_count                      = 2
  health_check_grace_period_seconds  = 180
  deployment_minimum_healthy_percent = 100
  deployment_maximum_percent         = 200
  wait_for_steady_state              = true
  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }
  network_configuration {
    subnets          = aws_subnet.public[*].id
    security_groups  = [aws_security_group.ecs_task.id]
    assign_public_ip = true
  }
  load_balancer {
    container_name   = "wordpress"
    container_port   = 80
    target_group_arn = aws_lb_target_group.ecs.arn
  }
  depends_on = [
    terraform_data.wordpress_ready, aws_lb_listener.ecs, aws_iam_role_policy.ecs_secret, aws_iam_role_policy_attachment.ecs_execution,
    aws_vpc_security_group_ingress_rule.db, aws_vpc_security_group_ingress_rule.efs,
  ]
}
