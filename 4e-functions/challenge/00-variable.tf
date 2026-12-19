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