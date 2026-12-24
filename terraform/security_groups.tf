# ALB SG - Allow HTTP from internet
resource "aws_security_group" "alb" {
  name        = "devlake-alb-sg"
  description = "Allow HTTP inbound to ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP from internet- Devlake config-ui port"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "devlake-alb-sg"
  }
}

# EC2 SG - Allow Devlake ports from ALB only
resource "aws_security_group" "ec2" {
  name        = "devlake-ec2-sg"
  description = "Allow Devlake ports to ALB"
  vpc_id      = aws_vpc.main.id

  # Devlake config-ui port 4000 from ALB only
  ingress {
    description     = "Devlake config-ui from ALB"
    from_port       = 4000
    to_port         = 4000
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  # SSH for troubleshooting
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # restrict to your IP in production
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "devlake-ec2-sg"
  }
}
