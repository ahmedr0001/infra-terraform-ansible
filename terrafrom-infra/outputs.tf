output "ec2_private_ips" {
  description = "The private IP addresses of the EC2 instances"
  value       = module.compute.ec2_private_ips
}

output "bastion_public_ip" {
  description = "The public IP address of the Bastion host"
  value       = module.bastion.bastion_instance_public_ip
}

output "alb_dns_name" {
  description = "The DNS name of the ALB"
  value       = module.compute.alb_dns_name
}

output "rds_endpoint" {
  description = "The endpoint of the RDS database instance"
  value       = module.compute.rds_endpoint
}
