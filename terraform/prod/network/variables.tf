variable "vpc_cidr" {
  description = "CIDR of the VPC"
  type        = string
  default     = "10.0.100.0/24"
}

variable "region" {
  description = "AWS Region"
  type        = string
}

variable "environment" {
  description = "Environment for resource naming"
  type        = string
}