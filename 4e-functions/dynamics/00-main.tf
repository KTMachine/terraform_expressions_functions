terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.0" }
  }
}

provider "aws" { region = "us-east-1" }

variable "rules" {
  type = list(object({ port = number, cidr = string, desc = string }))
  default = [
    { port = 22,  cidr = "203.0.113.0/24", desc = "ssh from home" },
    { port = 80,  cidr = "0.0.0.0/0",      desc = "http" },
    { port = 443, cidr = "0.0.0.0/0",      desc = "https" },
  ]
}

resource "aws_security_group" "web" {
  name = "kt-4e-lab-sg"

  dynamic "ingress" {
    for_each = [for r in var.rules : r if r.port != 22]
    iterator = rule
    content {
      description = rule.value.desc
      from_port   = rule.value.port
      to_port     = rule.value.port
      protocol    = "tcp"
      cidr_blocks = [rule.value.cidr]
    }
  }
}