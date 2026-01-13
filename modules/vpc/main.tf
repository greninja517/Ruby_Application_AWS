# Create a VPC
resource "aws_vpc" "ruby-vpc" {
  cidr_block = var.vpc.cidr
  enable_dns_hostnames=true
  enable_dns_support=true
  tags = {
    Name = var.vpc.name
  }
}

# Create an Internet Gateway
resource "aws_internet_gateway" "ruby-igw" {
  depends_on = [ aws_vpc.ruby-vpc ]
  vpc_id = aws_vpc.ruby-vpc.id
  tags = {
    Name = "${var.vpc.name}-igw"
  }
}

# Create subnets
resource "aws_subnet" "public-subnets" {
  for_each = var.subnets
  vpc_id     = aws_vpc.ruby-vpc.id
  cidr_block = each.value.cidr
  availability_zone = each.value.zone
  map_public_ip_on_launch = true

  tags = {
    Name = each.value.name
  }
}

# Create a route table
resource "aws_route_table" "public-rt" {
  vpc_id = aws_vpc.ruby-vpc.id
  tags = {
    Name = "${var.vpc.name}-public-rt"
  }
}

# Create routes
resource "aws_route" "a" {
    route_table_id = aws_route_table.public-rt.id
    destination_cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.ruby-igw.id
}

# Attach route table with subnets
resource "aws_route_table_association" "a" {
  for_each = aws_subnet.public-subnets
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public-rt.id
}

# Create security groups
resource "aws_security_group" "ruby-sg" {
  for_each = var.security_groups
  name        = each.value.name
  description = each.value.description
  vpc_id      = aws_vpc.ruby-vpc.id

}

# flatten converts higher dimesional list to single dimensional list
locals {
  ingress_rules = flatten([
    for sg_name, sg in var.security_groups : [
      for rule in sg.ingress : {
        sg_name = sg_name
        from_port = rule.from_port
        to_port = rule.to_port
        protocol = rule.protocol
        cidr  = rule.cidr
      }
    ]
  ])

  egress_rules = flatten([
    for sg_name, sg in var.security_groups : [
      for rule in sg.egress : {
        sg_name = sg_name
        from_port = rule.from_port
        to_port = rule.to_port
        protocol = rule.protocol
        cidr  = rule.cidr
      }
    ]
  ])
}

resource "aws_vpc_security_group_ingress_rule" "this" {
  for_each = {
    for rule in local.ingress_rules : 
    "${rule.sg_name}-${rule.from_port}-${rule.to_port}" => rule
  }
  
  security_group_id = aws_security_group.ruby-sg[each.value.sg_name].id
  cidr_ipv4         = each.value.cidr
  from_port         = each.value.from_port
  ip_protocol       = each.value.protocol
  to_port           = each.value.to_port
}

resource "aws_vpc_security_group_egress_rule" "this" {
  for_each = {
    for rule in local.egress_rules : 
    "egress-rule-${rule.sg_name}-${rule.protocol}-${rule.cidr}" => rule
  }

  security_group_id = aws_security_group.ruby-sg[each.value.sg_name].id
  from_port = each.value.from_port
  to_port = each.value.to_port
  cidr_ipv4         = each.value.cidr
  ip_protocol       = each.value.protocol
}
