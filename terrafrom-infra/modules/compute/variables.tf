variable "vpc_id" {
  type        = string
  description = "ID of the VPC"
}

variable "public_subnet_ids" {
  type        = list(string)
  description = "List of IDs of the public subnets for the frontend"
}
variable "app_subnet_ids" {
  type        = list(string)
  description = "List of IDs of the app subnets for the backend"
}

variable "alb_sg_id" {
  type        = string
  description = "ID of the ALB security group"
}

variable "ec2_sg_id" {
  type        = string
  description = "ID of the EC2 security group"
}

variable "db_sg_id" {
  type        = string
  description = "ID of the database security group"
}

#key that will used to ssh EC2
variable "key_name" {
  type        = string
  description = "The name of the SSH key pair to allow login access"
}

variable "ami_id" {
  type        = string
  description = "The AMI ID for the EC2 instances"
  default     = "ami-091138d0f0d41ff90"
}

variable "db_subnet_ids" {
  type        = list(string)
  description = "List of IDs of the database subnets for the RDS instance"
  
}