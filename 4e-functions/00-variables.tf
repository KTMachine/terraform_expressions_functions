# Exercises for Variables

# Project
variable "project" {
  type    = string
  default = "KT"
}

# Environment
variable "env" {
  type    = string
  default = "dev"
  validation {
    condition     = contains(["dev", "stage", "prod"], var.env)
    error_message = "env must be dev, stage, or prod"
  }
}

# VPC CIDR
variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

# Availability Zones
variable "azs" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

# Inbound Rules
variable "ingress_ports" {
  type    = list(number)
  default = [22, 80, 443]
}

# Extra Tags
variable "extra_tags" {
  type    = map(string)
  default = {}
}