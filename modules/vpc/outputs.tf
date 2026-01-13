output "vpc_id" {
  value = aws_vpc.ruby-vpc.id
}

output "subnet_ids" {
  value = {
    for key, subnet in aws_subnet.public-subnets :
    key => subnet.id
  }
}

output "security_group_ids" {
  value = {
    for key, sg in aws_security_group.ruby-sg :
    key => sg.id
  }
}