variable "aws_region" {
  description = "AWS Region"
  type        = string
}

variable "project_name" {
  description = "Project Name"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
}

variable "public_subnets" {
  description = "Public Subnets"
  type = map(object({
    cidr = string
    az   = string
  }))
}

variable "private_app_subnets" {
  description = "Private App Subnets"
  type = map(object({
    cidr = string
    az   = string
  }))
}

variable "private_data_subnets" {
  description = "Private Data Subnets"
  type = map(object({
    cidr = string
    az   = string
  }))
}
#################################################
# RabbitMQ
#################################################

variable "rabbitmq_username" {
  type = string
}

variable "rabbitmq_password" {
  type      = string
  sensitive = true
}
variable "key_name" {
  type = string
}