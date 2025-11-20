variable "aws_region" {
  description = "The AWS region where resources will be created."
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "The CIDR block for the public subnet."
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "The CIDR block for the private subnet."
  type        = string
  default     = "10.0.2.0/24"
}

variable "my_ip" {
  description = "Your public IP address to allow SSH access to the Nomad server."
  type        = string
  sensitive   = true # Mark as sensitive so it's not shown in logs
}




variable "instance_type" {
  description = "The EC2 instance type for the Nomad nodes."
  type        = string
  default     = "t2.micro"
}

variable "client_count" {
  description = "The number of Nomad client nodes to create."
  type        = number
  default     = 1
}

variable "key_name" {
  description = "The name of the SSH key pair in AWS."
  type        = string
  default     = "nomad-key"
}

variable "public_key_path" {
  description = "The local path to the public SSH key."
  type        = string
  default     = "~/.ssh/nomad-key.pub"
}
