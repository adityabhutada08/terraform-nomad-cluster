# 1. Find the latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# 2. Upload your public SSH key to AWS
resource "aws_key_pair" "nomad_key" {
  key_name   = var.key_name
  public_key = file(var.public_key_path)
}

# 3. Create the Nomad Server Instance
resource "aws_instance" "nomad_server" {
  ami                         = data.aws_ami.amazon_linux_2.id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.nomad_key.key_name
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.nomad_server.id]
  associate_public_ip_address = true
  
 # CHANGED: Use templatefile for consistency, even with no variables yet.
  user_data = templatefile("${path.module}/../scripts/install_nomad_server.sh.tpl", {})

  tags = {
    Name = "nomad-server"
  }
}

# 4. Create the Nomad Client Instances
resource "aws_instance" "nomad_client" {
  count                       = var.client_count
  ami                         = data.aws_ami.amazon_linux_2.id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.nomad_key.key_name
  subnet_id                   = aws_subnet.private.id
  vpc_security_group_ids      = [aws_security_group.nomad_client.id]
  associate_public_ip_address = false # Clients are in the private subnet

  # Render the client script template with the server's private IP
  user_data = templatefile("${path.module}/../scripts/install_nomad_client.sh.tpl", {
    server_private_ip = aws_instance.nomad_server.private_ip
  })

  tags = {
    Name = "nomad-client-${count.index}"
  }
}