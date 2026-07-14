#################################################
# Route53 Private Hosted Zone
#################################################

resource "aws_route53_zone" "private" {

  name = "vprofile"

  vpc {
    vpc_id = aws_vpc.main.id
  }

  tags = {
    Name = "vprofile-private-zone"
  }

}

#################################################
# Database Record
#################################################

resource "aws_route53_record" "db" {

  zone_id = aws_route53_zone.private.zone_id

  name = "db01.vprofile"

  type = "CNAME"

  ttl = 300

  records = [
    aws_db_instance.mysql.address
  ]

}

#################################################
# RabbitMQ Record
#################################################

resource "aws_route53_record" "rabbitmq" {

  zone_id = aws_route53_zone.private.zone_id

  name = "rmq01.vprofile"

  type = "CNAME"

  ttl = 300

  records = [
    split(":", trimprefix(aws_mq_broker.rabbitmq.instances[0].endpoints[0], "amqps://"))[0]
  ]

}

#################################################
# Memcached Record
#################################################

resource "aws_route53_record" "memcached" {

  zone_id = aws_route53_zone.private.zone_id

  name = "mc01.vprofile"

  type = "CNAME"

  ttl = 300

  records = [
    split(
      ":",
      aws_elasticache_cluster.memcached.configuration_endpoint
    )[0]
  ]

}
