/*local variables for different subnet types
this will save us from repeating the same condition in multiple places
*/
locals {
  public_subnets = {
    for k, v in var.subnets :
    k => v
    if v.subnet_type == "public"
  } #public-1 , public-2

  app_subnets = {
    for k, v in var.subnets :
    k => v
    if v.subnet_type == "app"
  } #app-1, app-2

  db_subnets = {
    for k, v in var.subnets :
    k => v
    if v.subnet_type == "db"
  } #db-1, db-2

  public_subnets_by_az = {
    for k, v in local.public_subnets : v.az => k
  }

  private_subnets = merge(local.app_subnets, local.db_subnets)
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "3tier-vpc"
  }
}

# this is famous convention to use this as a name for the resource and then we can use it in the output to get the id of this vpc
resource "aws_subnet" "this" {
  for_each = var.subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr_block
  availability_zone       = each.value.az
  map_public_ip_on_launch = each.value.subnet_type == "public" ? true : false

  tags = {
    Name = "3tier-subnet-${each.key}"
  }
}

#internet gatway to allow public subnet reach internet
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "3tier-igw"
  }
}

#Elastic IP to give it to nat gatway 
resource "aws_eip" "nat_eip" {
  for_each = local.public_subnets_by_az
  domain   = "vpc" # mean this EIP will be used for VPC, not EC2

  tags = {
    Name = "3tier-nat-eip-${each.key}"
  }
}

#nat gatway
resource "aws_nat_gateway" "nat" {
  for_each      = local.public_subnets_by_az
  allocation_id = aws_eip.nat_eip[each.key].id
  subnet_id     = aws_subnet.this[each.value].id # NAT gateway must live in a public subnet to reach the internet

  tags = {
    Name = "3tier-nat-${each.key}"
  }
  # depends_on = [aws_internet_gateway.igw]
}


#routing table for public subnet that forward any traffic to internet
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "3tier_public_rt"
  }
}


#routing table for private subnets
resource "aws_route_table" "private_rt" {
  for_each = local.private_subnets
  vpc_id   = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.nat[each.value.az].id
  }

  tags = {
    Name = "3tier_private_rt_${each.key}"
  }
}

# Public Subnet Association used to link routing table to subnet
resource "aws_route_table_association" "public_assoc" {
  for_each       = local.public_subnets
  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = aws_route_table.public_rt.id
}

# Private App Subnet Association
resource "aws_route_table_association" "private_app_assoc" {
  for_each       = local.app_subnets
  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = aws_route_table.private_rt[each.key].id
}

# Private DB Subnet Association
resource "aws_route_table_association" "private_db_assoc" {
  for_each       = local.db_subnets
  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = aws_route_table.private_rt[each.key].id
}