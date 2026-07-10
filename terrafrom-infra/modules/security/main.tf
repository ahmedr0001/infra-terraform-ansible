resource "aws_security_group" "alb_sg" {
  name        = "3tier-alb-sg"
  description = "Allow HTTP and HTTPS traffic from the internet to ALB"
  vpc_id      = var.vpc_id

# Allow inbound traffic for HTTP and HTTPS
  dynamic "ingress" {
    for_each = [80, 443]

    content {
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"  #-1 means all protocols
    cidr_blocks = ["0.0.0.0/0"]  # Allow all outbound traffic
  }

  tags = {
    Name = "3tier-alb-sg"
  }
}

resource "aws_security_group" "ec2_sg" {
  name        = "3tier-ec2-sg"
  description = "Allow Web traffic from ALB and SSH from Admin IP"
  vpc_id      = var.vpc_id

  # Web traffic coming ONLY from the ALB
  dynamic "ingress" {
    for_each = [80, 443]

    content {
      from_port       = ingress.value
      to_port         = ingress.value
      protocol        = "tcp"
      security_groups = [aws_security_group.alb_sg.id] # Direct reference to the ALB SG
    }
  }

  # SSH traffic coming ONLY from your Admin IP
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # this need to be changed to your admin IP address for security reasons
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "3tier-ec2-sg"
  }
}

#database security groups that allows only traffic come from backend secruity groups 
resource "aws_security_group" "rds_sg" {
  name   = "3tier-rds-sg"
  vpc_id = var.vpc_id

  dynamic "ingress" {
    for_each = [5432,3306] # The array we are looping through

    content {
      from_port       = ingress.value
      to_port         = ingress.value
      protocol        = "tcp"
      security_groups = [aws_security_group.ec2_sg.id]
    }
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}