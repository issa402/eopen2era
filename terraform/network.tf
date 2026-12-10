resource "aws_vpc" "lighthouse" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name    = "${var.name}-vpc"
    Purpose = "Independent out-of-band management"
  }

  lifecycle {
    precondition {
      condition = try(
        local.subnet_prefix_bits >= local.vpc_prefix_bits &&
        local.subnet_network_number >= local.vpc_network_number &&
        local.subnet_network_number + pow(2, 32 - local.subnet_prefix_bits) <= local.vpc_network_number + pow(2, 32 - local.vpc_prefix_bits),
        false
      )
      error_message = "public_subnet_cidr must be completely contained by vpc_cidr."
    }
  }
}

resource "aws_internet_gateway" "lighthouse" {
  vpc_id = aws_vpc.lighthouse.id
  tags   = { Name = "${var.name}-igw" }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.lighthouse.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = local.availability_zone
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.name}-public-${local.availability_zone}"
    Tier = "public"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.lighthouse.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.lighthouse.id
  }

  tags = { Name = "${var.name}-public" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}
