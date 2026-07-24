variable "public_subnet" {
  type        = string
  description = "ID of the public subnet for the bastion host"
  
}

variable "vpc_id" {
  type        = string
  description = "ID of the VPC where the bastion host will be deployed"
}

variable "key_name" {
  type        = string
  description = "Name of the SSH key pair to access the bastion host"
}

variable "ami_id" {
  type        = string
  description = "AMI ID for the bastion host"
}