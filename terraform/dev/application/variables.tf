variable "public_subnet_id" {
  description = "ID of one public subnet to deploy EC2 instance into"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC to deploy resources into"
  type        = string
}

variable "environment" {
  description = "Environment for resource naming"
  type        = string
}