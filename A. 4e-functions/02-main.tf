# Required Version and Terraform Data
terraform {
  required_version = ">= 1.12.0"
}

# Subnet
resource "terraform_data" "subnet" {
  for_each = local.public_subnets
  input = {
    name = "${local.name_prefix}-pub-${each.key}"
    cidr = each.value
    tags = local.common_tags
  }
}