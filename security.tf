# 1. Security Group for the Nomad Server
resource "aws_security_group" "nomad_server" {
  name        = "nomad-server-sg"
  description = "Allow traffic for Nomad server"
  vpc_id      = aws_vpc.nomad_vpc.id

  # Ingress Rules
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["${var.my_ip}/32"]
    description = "Allow SSH from my IP"
  }

  ingress {
    from_port   = 4646 # HTTP
    to_port     = 4648 # RPC, Serf
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
    description = "Allow Nomad TCP traffic from within the VPC"
  }

  ingress {
    from_port   = 4647 # Serf
    to_port     = 4648 # Serf
    protocol    = "udp"
    cidr_blocks = [var.vpc_cidr]
    description = "Allow Nomad UDP traffic from within the VPC"
  }

  # Egress Rule
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # All protocols
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = {
    Name = "nomad-server-sg"
  }
}
# 2. Security Group for the Nomad Clients
resource "aws_security_group" "nomad_client" {
  name        = "nomad-client-sg"
  description = "Allow traffic for Nomad clients"
  vpc_id      = aws_vpc.nomad_vpc.id

  # Ingress Rules
  ingress {
    from_port   = 4646
    to_port     = 4648
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
    description = "Allow Nomad TCP traffic from within the VPC"
  }

  ingress {
    from_port   = 4647
    to_port     = 4648
    protocol    = "udp"
    cidr_blocks = [var.vpc_cidr]
    description = "Allow Nomad UDP traffic from within the VPC"
  }

  # THIS IS THE NEW RULE TO ADD
  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    security_groups = [aws_security_group.nomad_server.id]
    description = "Allow app traffic from the Nomad server"
  }

  ingress {
    from_port   = 8080 # Example port for our Hello World app
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow Hello World app traffic from anywhere"
  }

  # Egress Rule
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = {
    Name = "nomad-client-sg"
  }
}