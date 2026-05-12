################################################################################################################################################################################################################################################
# VPC & Subnets                                                    
################################################################################################################################################################################################################################################

# VPC
resource "aws_vpc" "vpc" {
  cidr_block = var.vpc_cidr

  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = join("-", [var.environment, "vpc"])
  }
}

locals {
  private_subnet_cidrs = {
    join("-", [var.environment, "private-subnet1"]) = {
      cidr = cidrsubnet(var.vpc_cidr, 3, 0)
      az   = "a"
    }
    join("-", [var.environment, "private-subnet2"]) = {
      cidr = cidrsubnet(var.vpc_cidr, 3, 1)
      az   = "b"
    }
  }

  isolated_subnet_cidrs = {
    join("-", [var.environment, "isolated-subnet1"]) = {
      cidr = cidrsubnet(var.vpc_cidr, 3, 2)
      az   = "a"
    }
    join("-", [var.environment, "isolated-subnet2"]) = {
      cidr = cidrsubnet(var.vpc_cidr, 3, 3)
      az   = "b"
    }
  }

  public_subnet_cidrs = {
    join("-", [var.environment, "public-subnet1"]) = {
      cidr = cidrsubnet(var.vpc_cidr, 3, 4)
      az   = "a"
    }
    join("-", [var.environment, "public-subnet2"]) = {
      cidr = cidrsubnet(var.vpc_cidr, 3, 5)
      az   = "b"
    }
  }
}

# Private Subnets
resource "aws_subnet" "private" {
  for_each = local.private_subnet_cidrs

  cidr_block        = each.value.cidr
  vpc_id            = aws_vpc.vpc.id
  availability_zone = join("", [var.region, each.value.az])

  tags = {
    Name = each.key
  }
}

# Isolated Subnets
resource "aws_subnet" "isolated" {
  for_each = local.isolated_subnet_cidrs

  cidr_block        = each.value.cidr
  vpc_id            = aws_vpc.vpc.id
  availability_zone = join("", [var.region, each.value.az])

  tags = {
    Name = each.key
  }
}

# Public Subnets
resource "aws_subnet" "public" {
  for_each = local.public_subnet_cidrs

  cidr_block              = each.value.cidr
  vpc_id                  = aws_vpc.vpc.id
  availability_zone       = join("", [var.region, each.value.az])
  map_public_ip_on_launch = true

  tags = {
    Name = each.key
  }
}

# Internet Gateway for internet access in public subnets
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name = join("-", [var.environment, "igw"])
  }
}

# Route tables for subnets
resource "aws_route_table" "rt_private_sn" {
  vpc_id = aws_vpc.vpc.id

  # Missing a route to NAT Gateway or Transit Gateway here, this is not included to save demo costs

  tags = {
    Name = join("-", [var.environment, "private-rt"])
  }
}

resource "aws_route_table" "rt_isolated_sn" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name = join("-", [var.environment, "isolated-rt"])
  }
}

resource "aws_route_table" "rt_public_sn" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = join("-", [var.environment, "public-rt"])
  }
}

# Route table association to private subnets
resource "aws_route_table_association" "rt_private_association" {
  for_each       = aws_subnet.private
  subnet_id      = each.value.id
  route_table_id = aws_route_table.rt_private_sn.id
}

# Route table association to isolated subnets
resource "aws_route_table_association" "rt_isolated_association" {
  for_each       = aws_subnet.isolated
  subnet_id      = each.value.id
  route_table_id = aws_route_table.rt_isolated_sn.id
}

# Route table association to public subnets
resource "aws_route_table_association" "rt_public_association" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.rt_public_sn.id
}