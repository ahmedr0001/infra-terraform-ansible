variable "vpc_id" {
  type        = string
  description = "The ID of the VPC where security groups will be created"
}

variable "bastion_sg_id" {
  type        = string
  description = "The ID of the Bastion Security Group"
}