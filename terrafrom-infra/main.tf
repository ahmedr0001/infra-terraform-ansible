terraform {
  required_version = ">= 1.5.0"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "subnets" {
  description = "Map of subnets for the network module"
  type = map(object({
    cidr_block  = string
    subnet_type = string
    az          = string
  }))
}

module "network" {
  source   = "./modules/network"
  vpc_cidr = var.vpc_cidr
  subnets  = var.subnets
}
