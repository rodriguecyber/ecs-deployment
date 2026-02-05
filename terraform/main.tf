###########################################################
# VPC and Networking
###########################################################

resource "aws_vpc" "my_vpc" {
  cidr_block = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "ecs-vpc"
  }
}

# Public subnet
resource "aws_subnet" "public_subnet" {
  vpc_id            = aws_vpc.my_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "eu-north-1a"
  map_public_ip_on_launch = true

  tags = { Name = "public-subnet" }
}

# Private subnet
resource "aws_subnet" "private_subnet" {
  vpc_id            = aws_vpc.my_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "eu-north-1b"

  tags = { Name = "private-subnet" }
}

###########################################################
# Security Groups
###########################################################

# ALB Security Group
resource "aws_security_group" "alb_sg" {
  name   = "alb-sg"
  vpc_id = aws_vpc.my_vpc.id

  description = "Allow HTTP traffic from the internet"
  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

###########################################################
# Load Balancer
###########################################################

resource "aws_lb" "ecs_alb" {
  name               = "ecs-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = [aws_subnet.public_subnet.id]

  enable_deletion_protection = false
}

resource "aws_lb_target_group" "ecs_backend" {
  name        = "ecs-backend-tg"
  port        = 5000
  protocol    = "HTTP"
  vpc_id      = aws_vpc.my_vpc.id
  target_type = "ip"

  health_check {
    path                = "/health"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

resource "aws_lb_listener" "http_listener" {
  load_balancer_arn = aws_lb.ecs_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.ecs_backend.arn
  }
}

###########################################################
# ECS Cluster & Services
###########################################################

module "ecs" {
  source = "terraform-aws-modules/ecs/aws"

  cluster_name = "ecs-integrated"

  cluster_configuration = {
    execute_command_configuration = {
      logging = "OVERRIDE"
      log_configuration = {
        cloud_watch_log_group_name = "/aws/ecs/aws-ec2"
      }
    }
  }

  cluster_capacity_providers = ["FARGATE", "FARGATE_SPOT"]
  default_capacity_provider_strategy = {
    FARGATE = { weight = 50, base = 20 }
    FARGATE_SPOT = { weight = 50 }
  }

  services = {
    my-app-service = {
      cpu    = 1024
      memory = 2048

      container_definitions = {
        fluent-bit = {
          cpu       = 512
          memory    = 1024
          essential = true
          image     = "906394416424.dkr.ecr.us-west-2.amazonaws.com/aws-for-fluent-bit:stable"
          firelensConfiguration = { type = "fluentbit" }
          memoryReservation      = 50
        }

        my-app = {
          cpu       = 512
          memory    = 1024
          essential = true
          image     = "docker.io/rwigara/my-app-image:latest"
          portMappings = [
            {
              name          = "my-app"
              containerPort = 5000
              protocol      = "tcp"
            }
          ]

          readonlyRootFilesystem = false

          dependsOn = [
            { containerName = "fluent-bit", condition = "START" }
          ]

          enable_cloudwatch_logging = true
          logConfiguration = {
            logDriver = "awsfirelens"
            options = {
              Name                    = "firehose"
              region                  = "eu-west-1"
              delivery_stream         = "my-stream"
              log-driver-buffer-limit = "2097152"
            }
          }

          memoryReservation = 100
        }
      }

      load_balancer = {
        service = {
          target_group_arn = aws_lb_target_group.ecs_backend.arn
          container_name   = "my-app"
          container_port   = 5000
        }
      }

      subnet_ids = [
        aws_subnet.private_subnet.id,
        aws_subnet.public_subnet.id
      ]

      # ECS module will create internal SG for the tasks
      security_group_ingress_rules = {
        alb_5000 = {
          from_port                    = 5000
          to_port                      = 5000
          ip_protocol                  = "tcp"
          referenced_security_group_id = aws_security_group.alb_sg.id
        }
      }

      security_group_egress_rules = {
        all = {
          ip_protocol = "-1"
          cidr_ipv4   = "0.0.0.0/0"
        }
      }
    }
  }

  tags = {
    Environment = "Development"
    Project     = "Example"
  }
}
