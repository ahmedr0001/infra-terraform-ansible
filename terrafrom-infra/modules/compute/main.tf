resource "aws_lb" "alb" {
  name               = "alb"
  internal           = false  #to make it public with an ip and accessible from the internet
  load_balancer_type = "application"
  security_groups    = [var.alb_sg_id]
  subnets            = var.public_subnet_ids

  enable_deletion_protection = false

  tags = {
    Name = "3tier-alb"
  }
}

# traffic alb will be routed to this target group
resource "aws_lb_target_group" "alb_target_group" {
  name     = "alb-target-group"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/" # The path to use for the health check
    interval            = 30
    timeout             = 5   #Time in seconds to wait for a response from the health check before considering it failed
    healthy_threshold   = 2   # Number of consecutive successful checks required before considering the target healthy
    unhealthy_threshold = 2   # Number of consecutive failed checks required before considering the target unhealthy
    matcher             = "200-299"   # HTTP status codes that indicate a healthy response
  }

  tags = {
    Name = "3tier-alb-target-group"
  }
  
}

# traget group attachment to attach the app instances to the target group
resource "aws_lb_target_group_attachment" "alb_target_group_attachment" {
  count            = length(var.app_subnet_ids)
  target_group_arn = aws_lb_target_group.alb_target_group.arn
  target_id        = aws_instance.app[count.index].id # The ID of the target instances
  port             = 80
}

# Create an ALB listener to listen for incoming traffic on port 80 and forward it to the target group
resource "aws_lb_listener" "alb_listener" {
  load_balancer_arn = aws_lb.alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"    # to pass the traffic to the target group
    target_group_arn = aws_lb_target_group.alb_target_group.arn   
  }
}

# App EC2 Instance (Nginx Web Server)
resource "aws_instance" "app" {
  count = length(var.app_subnet_ids)
  ami                    = var.ami_id
  instance_type          = "t3.micro"
  subnet_id              = var.app_subnet_ids[count.index]
  vpc_security_group_ids = [var.ec2_sg_id]
  key_name               = var.key_name

  tags = {
    Name = "3tier-app-${count.index + 1}"
  }
}


#create a database subnet group to specify the subnets for the RDS instance
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "tier3-db-subnet-group"
  
  subnet_ids = var.db_subnet_ids 

  tags = {
    Name = "tier3-db-subnet-group"
  }
}

#RDS Database Instance ()
resource "aws_db_instance" "db" {
  allocated_storage    = 20
  db_name              = "mydb"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = "password123"
  parameter_group_name = "default.mysql8.0"
  multi_az             = true
  skip_final_snapshot  = true   #to make sure that the database is deleted without creating a final snapshot
  vpc_security_group_ids = [var.db_sg_id]
  db_subnet_group_name   = aws_db_subnet_group.db_subnet_group.name

  tags = {
    Name = "3tier-db"
  }
}