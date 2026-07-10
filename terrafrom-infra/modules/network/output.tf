# Output the IDs of the app subnets

/* Idea here is that we will loop on our Variables  because it includes the subnet types and this 
not included in attributes after creation of this subnet so we loop on it and here we have the same key between
variables and resources so after checking the type we can return the ID */

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = [for key, subnet in var.subnets : aws_subnet.this[key].id if subnet.subnet_type == "public"]
}


output "app_subnet_ids" {
  description = "List of app subnet IDs"
  value       = [for key, subnet in var.subnets : aws_subnet.this[key].id if subnet.subnet_type == "app"]
}

output "db_subnet_ids" {
  description = "List of db subnet IDs"
  value       = [for key, subnet in var.subnets : aws_subnet.this[key].id if subnet.subnet_type == "db"]
}

output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main.id
}
