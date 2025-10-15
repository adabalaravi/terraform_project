resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = merge({ Name = var.vpc_name }, var.tags)
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id
  tags   = merge({ Name = "${var.vpc_name}-igw" }, var.tags)
}

resource "aws_subnet" "public" {
  for_each = var.public_subnets
  vpc_id = aws_vpc.this.id
  cidr_block = each.value.cidr
  availability_zone = each.value.az
  map_public_ip_on_launch = true
  tags = merge({ Name = "${var.vpc_name}-public-${each.key}", Type = "public" }, var.tags)
}


resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}


resource "aws_subnet" "private" {
  for_each = var.private_subnets
  vpc_id = aws_vpc.this.id
  cidr_block = each.value.cidr
  availability_zone = each.value.az
  tags = merge({ Name = "${var.vpc_name}-private-${each.key}", Type = "private" }, var.tags)
}

resource "aws_eip" "nat" {
  for_each = var.private_subnets
  domain = "vpc"
  tags = merge({ Name = "${var.vpc_name}-nat-eip-${each.key}" }, var.tags)
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id
  route {
     cidr_block = "0.0.0.0/0" 
     gateway_id = aws_internet_gateway.this.id 
  }
  tags = merge({ Name = "${var.vpc_name}-public-rt" }, var.tags)
}

resource "aws_nat_gateway" "this" {
  for_each = var.private_subnets
  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = element(values(aws_subnet.public), index(keys(var.private_subnets), each.key)).id
  tags = merge({ Name = "${var.vpc_name}-nat-${each.key}" }, var.tags)
  depends_on = [aws_internet_gateway.this]
}

resource "aws_route_table" "private" {
  for_each = aws_nat_gateway.this
  vpc_id = aws_vpc.this.id
  route { 
    cidr_block = "0.0.0.0/0"
     nat_gateway_id = each.value.id 
     }
  tags = merge({ Name = "${var.vpc_name}-private-rt-${each.key}" }, var.tags)
}

resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private
  subnet_id      = each.value.id
  route_table_id = aws_route_table.private[each.key].id
}