variable "vpc_cidr" {
  type        = string
  description = "The CIDR block for the VPC"
}

variable "subnets" {
  type        = map(map(string))
  description = "Map of subnets with their configurations"
}

variable "ami_id" {
  type        = string
  description = "The AMI ID for the EC2 instances"
}

