resource "aws_lb" "main" {
  name               = "devlake-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]

  # ALB spans all 2 AZs

  subnets = [
    aws_subnet.public_az1.id,
    aws_subnet.public_az2.id,

  ]
  tags = {
    Name = "devlake-alb"
  }
}

# Target Group - config-ui port 4000

resource "aws_lb_target_group" "config_ui" {
  name        = "devlake-tg-configui"
  port        = 4000
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "instance"

  health_check {
    enabled             = true
    path                = "/health_checks/default"
    port                = "traffic-port"
    protocol            = "HTTP"
    matcher             = "200-399"
    interval            = 60
    timeout             = 10
    healthy_threshold   = 2
    unhealthy_threshold = 5
  }

  tags = {
    Name = "devlake-tg-configui"
  }

}


# Target group attachments - register EC2

resource "aws_lb_target_group_attachment" "config_ui" {
  target_group_arn = aws_lb_target_group.config_ui.arn
  target_id        = aws_instance.devlake.id
  port             = 4000

}

# Listener - HTTP port 80  ---> forward to config-ui

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.config_ui.arn
  }

}

  