#load balancer link
output "alb_dns_name" {
  description = "The DNS name of the ALB"
  value       = aws_lb.alb.dns_name
}


output "ec2_private_ips" {
  description = "The private IP addresses of the EC2 instances"
  value       = aws_instance.app[*].private_ip #automaticallly get the private IPs of all the instances in the app module
}

#rds database endpoint link
output "rds_endpoint" {
  description = "The endpoint of the RDS database instance"
  value       = aws_db_instance.db.endpoint
}