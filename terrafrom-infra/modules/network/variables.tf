variable "vpc_cidr" {
  description = "The CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnets" {
  description = "A map of subnet configurations, where each key is a unique identifier for the subnet and the value is an object"
  type = map(object({
    cidr_block  = string
    subnet_type = string
    az          = string
  }))
}