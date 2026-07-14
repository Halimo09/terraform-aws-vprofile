#################################################
# ALB Security Group
#################################################

resource "aws_security_group" "alb_sg" {

  name        = "${var.project_name}-alb-sg"
  description = "Security Group for Application Load Balancer"
  vpc_id      = aws_vpc.main.id

  ingress {

    description = "HTTP"

    from_port = 80

    to_port = 80

    protocol = "tcp"

    cidr_blocks = ["0.0.0.0/0"]

  }

  egress {

    from_port = 0

    to_port = 0

    protocol = "-1"

    cidr_blocks = ["0.0.0.0/0"]

  }

  tags = {

    Name = "${var.project_name}-alb-sg"

  }

}
#################################################
# Tomcat Security Group
#################################################

resource "aws_security_group" "tomcat_sg" {

  name        = "${var.project_name}-tomcat-sg"
  description = "Security Group for Tomcat Servers"

  vpc_id = aws_vpc.main.id

  ingress {

    description = "Tomcat"

    from_port = 8080

    to_port = 8080

    protocol = "tcp"

    security_groups = [

      aws_security_group.alb_sg.id

    ]

  }

  egress {

    from_port = 0

    to_port = 0

    protocol = "-1"

    cidr_blocks = ["0.0.0.0/0"]

  }

  tags = {

    Name = "${var.project_name}-tomcat-sg"

  }

}
#################################################
# Backend Security Group
#################################################

resource "aws_security_group" "backend_sg" {

  name = "${var.project_name}-backend-sg"

  description = "Security Group for Backend Services"

  vpc_id = aws_vpc.main.id

  ingress {

    description = "MySQL"

    from_port = 3306

    to_port = 3306

    protocol = "tcp"

    security_groups = [

      aws_security_group.tomcat_sg.id

    ]

  }

  ingress {

    description = "RabbitMQ"

    from_port = 5672

    to_port = 5672

    protocol = "tcp"

    security_groups = [

      aws_security_group.tomcat_sg.id

    ]

  }

  ingress {

    description = "Memcached"

    from_port = 11211

    to_port = 11211

    protocol = "tcp"

    security_groups = [

      aws_security_group.tomcat_sg.id

    ]

  }

  ingress {

    description = "OpenSearch"

    from_port = 443

    to_port = 443

    protocol = "tcp"

    security_groups = [

      aws_security_group.tomcat_sg.id

    ]

  }

  egress {

    from_port = 0

    to_port = 0

    protocol = "-1"

    cidr_blocks = ["0.0.0.0/0"]

  }

  tags = {

    Name = "${var.project_name}-backend-sg"

  }

}