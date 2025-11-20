output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.nomad_vpc.id
}

output "public_subnet_id" {
  description = "The ID of the public subnet"
  value       = aws_subnet.public.id
}

output "private_subnet_id" {
  description = "The ID of the private subnet"
  value       = aws_subnet.private.id
}

output "nomad_server_sg_id" {
  description = "The ID of the Nomad server security group"
  value       = aws_security_group.nomad_server.id
}

output "nomad_client_sg_id" {
  description = "The ID of the Nomad client security group"
  value       = aws_security_group.nomad_client.id
}





output "nomad_server_public_ip" {
  description = "The public IP address of the Nomad server."
  value       = aws_instance.nomad_server.public_ip
}

output "nomad_client_private_ips" {
  description = "The private IP addresses of the Nomad clients."
  value       = [for instance in aws_instance.nomad_client : instance.private_ip]
}
