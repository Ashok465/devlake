resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "devlake-vpc"
  }

}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "devlake-igw"
  }
}

# Public subnet AZ1 - EC2 lives here
resource "aws_subnet" "public_az1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-south-2a"
  map_public_ip_on_launch = true

  tags = {
    Name = "devlake-subnet-az1"
  }

}

# Public subnet AZ2 - ALB lives here
resource "aws_subnet" "public_az2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-south-2b"
  map_public_ip_on_launch = true

  tags = {
    Name = "devlake-subnet-az2"
  }

}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "devlake-rt-public"
  }

}

resource "aws_route_table_association" "az1" {
  subnet_id      = aws_subnet.public_az1.id
  route_table_id = aws_route_table.public.id

}

resource "aws_route_table_association" "az2" {
  subnet_id      = aws_subnet.public_az2.id
  route_table_id = aws_route_table.public.id

}