#################################################
# RDS Subnet Group
#################################################

resource "aws_db_subnet_group" "rds" {

  name = "${var.project_name}-db-subnet-group"

  subnet_ids = [

    aws_subnet.private_data["data_a"].id,

    aws_subnet.private_data["data_b"].id

  ]

  tags = {

    Name = "${var.project_name}-db-subnet-group"

  }

}
#################################################
# Amazon RDS
#################################################

resource "aws_db_instance" "mysql" {

  identifier = "vprofile-db"

  engine = "mysql"

  engine_version = "8.0"

  instance_class = "db.t3.micro"

  allocated_storage = 20

  storage_type = "gp2"

  db_name = "accounts"

  username = "admin"

  password = "vprodbpass"

  port = 3306

  publicly_accessible = false

  multi_az = false

  skip_final_snapshot = true

  deletion_protection = false

  vpc_security_group_ids = [

    aws_security_group.backend_sg.id

  ]

  db_subnet_group_name = aws_db_subnet_group.rds.name

  tags = {

    Name = "vprofile-rds"

  }

}
#################################################
# Amazon MQ
#################################################

resource "aws_mq_broker" "rabbitmq" {

  broker_name = "vprofile-rabbitmq"

  engine_type    = "RabbitMQ"
  engine_version = "3.13"

  host_instance_type = "mq.m5.large"

  deployment_mode = "SINGLE_INSTANCE"

  publicly_accessible = false

  subnet_ids = [
    aws_subnet.private_data["data_a"].id
  ]

  security_groups = [
    aws_security_group.backend_sg.id
  ]

  user {
    username = var.rabbitmq_username
    password = var.rabbitmq_password
  }

  auto_minor_version_upgrade = true

  tags = {
    Name = "vprofile-rabbitmq"
  }
}
#################################################
# ElastiCache Subnet Group
#################################################

resource "aws_elasticache_subnet_group" "cache" {

  name = "vprofile-cache-subnet-group"

  subnet_ids = [
    aws_subnet.private_data["data_a"].id,
    aws_subnet.private_data["data_b"].id
  ]
}
#################################################
# ElastiCache Memcached
#################################################

resource "aws_elasticache_cluster" "memcached" {

  cluster_id = "vprofile-cache"

  engine = "memcached"

  node_type = "cache.t3.micro"

  num_cache_nodes = 1

  port = 11211

  subnet_group_name = aws_elasticache_subnet_group.cache.name

  security_group_ids = [
    aws_security_group.backend_sg.id
  ]

  tags = {
    Name = "vprofile-cache"
  }
}