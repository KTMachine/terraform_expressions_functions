# Required Version and Terraform Info
terraform {
  required_version = ">= 1.12.0"
}

# Subnet
resource "terraform_data" "subnet" {
  for_each = local.all_subnets
  input = {
    name = "${local.name_prefix}-${each.key}"
    cidr = each.value
  }
}