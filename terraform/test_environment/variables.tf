variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "subnet_cidr" {
  type    = string
  default = "10.0.1.0/24"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "db_username" {
  type    = string
  default = "adminuser"
}

variable "db_password" {
  type    = string
  default = "TestPass123!" # Change this for production
}

variable "db_name" {
  type    = string
  default = "testdb"
}

variable "tag_key" {
  type    = string
  default = "AutoDecom"
}

variable "tag_value" {
  type    = string
  default = "True"
}
