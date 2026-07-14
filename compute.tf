#################################################
# IAM ROLE
#################################################

resource "aws_iam_role" "ec2_role" {

  name = "vprofile-ec2-role"

  assume_role_policy = jsonencode({

    Version = "2012-10-17"

    Statement = [

      {

        Effect = "Allow"

        Principal = {

          Service = "ec2.amazonaws.com"

        }

        Action = "sts:AssumeRole"

      }

    ]

  })

}

#################################################
# SSM Managed Policy
#################################################

resource "aws_iam_role_policy_attachment" "ssm" {

  role = aws_iam_role.ec2_role.name

  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"

}

#################################################
# IAM Instance Profile
#################################################

resource "aws_iam_instance_profile" "ec2_profile" {

  name = "vprofile-ec2-profile"

  role = aws_iam_role.ec2_role.name

}

#################################################
# TARGET GROUP
#################################################

resource "aws_lb_target_group" "tomcat" {

  name = "vprofile-tg"

  port = 8080

  protocol = "HTTP"

  target_type = "instance"

  vpc_id = aws_vpc.main.id

  health_check {

    enabled = true

    path = "/"

    matcher = "200-399"

    interval = 30

    timeout = 5

    healthy_threshold = 2

    unhealthy_threshold = 3

  }

}

#################################################
# APPLICATION LOAD BALANCER
#################################################

resource "aws_lb" "alb" {

  name = "vprofile-alb"

  internal = false

  load_balancer_type = "application"

  security_groups = [

    aws_security_group.alb_sg.id

  ]

  subnets = [

    aws_subnet.public["public_a"].id,

    aws_subnet.public["public_b"].id

  ]

  enable_deletion_protection = false

  tags = {

    Name = "vprofile-alb"

  }

}

#################################################
# LISTENER
#################################################

resource "aws_lb_listener" "http" {

  load_balancer_arn = aws_lb.alb.arn

  port = 80

  protocol = "HTTP"

  default_action {

    type = "forward"

    target_group_arn = aws_lb_target_group.tomcat.arn

  }

}


#################################################
# Amazon Linux 2
#################################################

data "aws_ami" "amazonlinux2" {

  most_recent = true

  owners = ["137112412989"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

}

#################################################
# Launch Template
#################################################

resource "aws_launch_template" "tomcat" {

  name_prefix   = "vprofile-"
  image_id = data.aws_ami.amazonlinux2.id
  instance_type = "t3.micro"

  key_name = var.key_name

  vpc_security_group_ids = [
    aws_security_group.tomcat_sg.id
  ]

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  user_data = base64encode(<<EOF
#!/bin/bash
set -x

yum install -y \
java-1.8.0-openjdk \
java-1.8.0-openjdk-devel \
git \
maven \
wget \
tar \
unzip

systemctl enable amazon-ssm-agent

systemctl start amazon-ssm-agent

JAVA_HOME=/usr/lib/jvm/java-1.8.0-openjdk
export JAVA_HOME
export PATH=$JAVA_HOME/bin:$PATH

echo "========== JAVA =========="

java -version

javac -version

echo $JAVA_HOME

readlink -f $(which java)

cd /tmp

wget https://archive.apache.org/dist/tomcat/tomcat-9/v9.0.75/bin/apache-tomcat-9.0.75.tar.gz

tar -xzf apache-tomcat-9.0.75.tar.gz

useradd -r -m -d /usr/local/tomcat -s /sbin/nologin tomcat || true

mkdir -p /usr/local/tomcat

cp -r apache-tomcat-9.0.75/* /usr/local/tomcat/

chown -R tomcat:tomcat /usr/local/tomcat

cat > /etc/systemd/system/tomcat.service <<SERVICE
[Unit]
Description=Apache Tomcat
After=network.target

[Service]

Type=forking

User=tomcat
Group=tomcat

Environment=JAVA_HOME=$JAVA_HOME
Environment=CATALINA_HOME=/usr/local/tomcat
Environment=CATALINA_BASE=/usr/local/tomcat
Environment=CATALINA_PID=/usr/local/tomcat/temp/tomcat.pid

ExecStart=/usr/local/tomcat/bin/startup.sh
ExecStop=/usr/local/tomcat/bin/shutdown.sh

Restart=always

[Install]
WantedBy=multi-user.target
SERVICE

systemctl daemon-reload
systemctl enable tomcat

mkdir -p /opt
cd /opt

git clone -b Master https://github.com/abdelrahmanonline4/sourcecodeseniorwr.git

cd sourcecodeseniorwr

sed -i 's|jdbc:mysql://db01:3306|jdbc:mysql://db01.vprofile:3306|' src/main/resources/application.properties

sed -i '/jdbc.username=/c jdbc.username=admin' src/main/resources/application.properties
sed -i '/jdbc.password=/c jdbc.password=vprodbpass' src/main/resources/application.properties

sed -i 's|memcached.active.host=mc01|memcached.active.host=mc01.vprofile|' src/main/resources/application.properties
sed -i 's|memcached.standBy.host=mc01|memcached.standBy.host=mc01.vprofile|' src/main/resources/application.properties

sed -i 's|rabbitmq.address=rmq01|rabbitmq.address=rmq01.vprofile|' src/main/resources/application.properties
sed -i '/rabbitmq.username=/c rabbitmq.username=vprofile' src/main/resources/application.properties
sed -i '/rabbitmq.password=/c rabbitmq.password=Vprofile123!' src/main/resources/application.properties

sed -i '/rabbitmq.port=/c rabbitmq.port=5671' src/main/resources/application.properties

java -version
javac -version
mvn -version

mvn clean install -DskipTests

echo "========== BUILD RESULT =========="

ls -lah target

systemctl stop tomcat

rm -rf /usr/local/tomcat/webapps/*

if [ ! -f target/vprofile-v2.war ]; then
    echo "WAR file was not created!"
    exit 1
fi

cp target/vprofile-v2.war /usr/local/tomcat/webapps/ROOT.war

chown -R tomcat:tomcat /usr/local/tomcat/webapps

systemctl start tomcat
sleep 30
systemctl status tomcat --no-pager || true

curl -I http://localhost:8080 || true

sudo ls -lah /usr/local/tomcat/webapps

sudo ls -lah /usr/local/tomcat/webapps/ROOT

EOF
  )

  tag_specifications {

    resource_type = "instance"

    tags = {
      Name = "vprofile-tomcat"
    }

  }

}

#################################################
# Auto Scaling Group
#################################################

resource "aws_autoscaling_group" "tomcat" {

  name = "vprofile-asg"

  desired_capacity = 1

  min_size = 1

  max_size = 1

  vpc_zone_identifier = [

    aws_subnet.private_app["app_a"].id,

    aws_subnet.private_app["app_b"].id

  ]

  target_group_arns = [

    aws_lb_target_group.tomcat.arn

  ]

  health_check_type = "ELB"

  health_check_grace_period = 900

  launch_template {

    id = aws_launch_template.tomcat.id

    version = "$Latest"

  }

  tag {

    key = "Name"

    value = "vprofile-tomcat"

    propagate_at_launch = true

  }

}

#################################################
# Outputs
#################################################

output "alb_dns_name" {

  value = aws_lb.alb.dns_name

}

output "target_group_arn" {

  value = aws_lb_target_group.tomcat.arn

}