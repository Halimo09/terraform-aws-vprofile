# Terraform AWS VProfile Infrastructure

## Overview

This project provisions the complete infrastructure required to deploy the **VProfile Java Web Application** on AWS using **Terraform**.

The infrastructure was built from scratch following Infrastructure as Code (IaC) principles and includes networking, compute, managed database, messaging, caching, load balancing, and DNS.

---



![AWS Architecture](images/Architecture.png)
## Architecture

Internet
        │
        ▼
Application Load Balancer
        │
        ▼
Auto Scaling Group
        │
 ┌───────────────┐
 │               │
EC2 (Tomcat)   EC2 (Tomcat)
 │               │
 └───────────────┘
        │
        ▼
Private Route53 Zone

 ├── Amazon RDS (MySQL)
 ├── Amazon MQ (RabbitMQ)
 └── Amazon ElastiCache (Memcached)

---

## AWS Services Used

- Amazon VPC
- Public & Private Subnets
- Internet Gateway
- NAT Gateway
- Route Tables
- Security Groups
- IAM Role & Instance Profile
- EC2 Launch Template
- Auto Scaling Group
- Application Load Balancer
- Target Group
- Amazon RDS MySQL
- Amazon MQ (RabbitMQ)
- Amazon ElastiCache (Memcached)
- Route53 Private Hosted Zone

---

## Project Structure

```
.
├── compute.tf
├── infrastructure.tf
├── networking.tf
├── outputs.tf
├── provider.tf
├── route53.tf
├── security.tf
├── variables.tf
├── userdata/
│   └── tomcat.sh
└── README.md
```

---

## Features

- Infrastructure fully provisioned using Terraform
- Highly available VPC across two Availability Zones
- Private application architecture
- Auto Scaling deployment
- Application Load Balancer
- Managed MySQL database (Amazon RDS)
- Managed RabbitMQ (Amazon MQ)
- Managed Memcached (Amazon ElastiCache)
- Private DNS using Route53
- Automatic deployment of the VProfile application on EC2
- Automatic Tomcat installation and configuration

---

## Deployment

```bash
terraform init

terraform fmt

terraform validate

terraform plan

terraform apply
```

---

## Technologies

- Terraform
- AWS
- Linux
- Apache Tomcat
- Java
- Maven
- MySQL
- RabbitMQ
- Memcached

---

## Author

**Mahmoud ABdelHalim**

## Challenges Solved

During the implementation several deployment issues were identified and resolved, including:

- RabbitMQ instance type compatibility with Amazon MQ.
- Java runtime compatibility for the application.
- Tomcat service configuration.
- Route53 private DNS configuration.
- Application Load Balancer health check failures.
- Database initialization and SQL import.
- EC2 bootstrap automation using Terraform User Data.
- Integration between EC2, RDS, RabbitMQ and ElastiCache.