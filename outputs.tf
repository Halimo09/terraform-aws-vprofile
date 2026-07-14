####################################
# VPC
####################################

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

####################################
# Public Subnets
####################################

output "public_subnet_ids" {
  description = "Public Subnet IDs"
  value = {
    for k, subnet in aws_subnet.public :
    k => subnet.id
  }
}

####################################
# Private App Subnets
####################################

output "private_app_subnet_ids" {
  description = "Private App Subnet IDs"
  value = {
    for k, subnet in aws_subnet.private_app :
    k => subnet.id
  }
}

####################################
# Private Data Subnets
####################################

output "private_data_subnet_ids" {
  description = "Private Data Subnet IDs"
  value = {
    for k, subnet in aws_subnet.private_data :
    k => subnet.id
  }
}
#elastic ip 
#################################################
# Elastic IP
#################################################

resource "aws_eip" "nat" {
  domain = "vpc"

  depends_on = [
    aws_internet_gateway.igw
  ]

  tags = {
    Name = "${var.project_name}-nat-eip"
  }
}
#NAT gateway 
#################################################
# NAT Gateway
#################################################

resource "aws_nat_gateway" "nat" {

  allocation_id = aws_eip.nat.id

  subnet_id = aws_subnet.public["public_a"].id

  tags = {
    Name = "${var.project_name}-nat"
  }

  depends_on = [
    aws_internet_gateway.igw
  ]
}
#################################################
# Public Route Table


resource "aws_route_table" "public" {

  vpc_id = aws_vpc.main.id

  route {

    cidr_block = "0.0.0.0/0"

    gateway_id = aws_internet_gateway.igw.id

  }

  tags = {
    Name = "${var.project_name}-public-rt"
  }

}
#################################################
# Private Route Table
#################################################

resource "aws_route_table" "private" {

  vpc_id = aws_vpc.main.id

  route {

    cidr_block = "0.0.0.0/0"

    nat_gateway_id = aws_nat_gateway.nat.id

  }

  tags = {
    Name = "${var.project_name}-private-rt"
  }

}
#################################################
# Public Route Table Association
#################################################

resource "aws_route_table_association" "public" {

  for_each = aws_subnet.public

  subnet_id = each.value.id

  route_table_id = aws_route_table.public.id

}
#################################################
# Private App Route Table Association
#################################################

resource "aws_route_table_association" "private_app" {

  for_each = aws_subnet.private_app

  subnet_id = each.value.id

  route_table_id = aws_route_table.private.id

}
#################################################
# Private Data Route Table Association
#################################################

resource "aws_route_table_association" "private_data" {

  for_each = aws_subnet.private_data

  subnet_id = each.value.id

  route_table_id = aws_route_table.private.id

}
output "rds_endpoint" {
  description = "Amazon RDS Endpoint"
  value       = aws_db_instance.mysql.endpoint
}

output "rds_address" {
  description = "Amazon RDS Address"
  value       = aws_db_instance.mysql.address
}
#################################################
# RabbitMQ
#################################################

output "rabbitmq_endpoint" {
  value = aws_mq_broker.rabbitmq.instances[0].endpoints
}

#################################################
# ElastiCache
#################################################

output "memcached_endpoint" {
  value = aws_elasticache_cluster.memcached.configuration_endpoint
}


output "private_hosted_zone_id" {
  value = aws_route53_zone.private.zone_id
}

output "private_hosted_zone_name" {
  value = aws_route53_zone.private.name
}