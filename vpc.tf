# 1. Create the Virtual Private Cloud (VPC)
resource "aws_vpc" "nomad_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "nomad-vpc"
  }
}

# 2. Create the Public Subnet
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.nomad_vpc.id
  cidr_block              = var.public_subnet_cidr
  map_public_ip_on_launch = true
  availability_zone       = "${var.aws_region}a"

  tags = {
    Name = "nomad-public-subnet"
  }
}

# 3. Create the Private Subnet
resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.nomad_vpc.id
  cidr_block              = var.private_subnet_cidr
  availability_zone       = "${var.aws_region}b"

  tags = {
    Name = "nomad-private-subnet"
  }
}

# 4. Create an Internet Gateway for the public subnet
resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.nomad_vpc.id

  tags = {
    Name = "nomad-igw"
  }
}

# 5. Create a public route table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.nomad_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name = "nomad-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# 6. Create Elastic IP and NAT Gateway for the private subnet
resource "aws_eip" "nat" {
  domain = "vpc"
  depends_on = [aws_internet_gateway.gw]
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public.id
  depends_on    = [aws_internet_gateway.gw]

  tags = {
    Name = "nomad-nat-gw"
  }
}

# 7. Create a private route table
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.nomad_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = {
    Name = "nomad-private-rt"
  }
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}