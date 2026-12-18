# Outputs
output "name_prefix" { value = local.name_prefix }
output "instance_type" { value = local.instance_type }
output "public_subnets" { value = local.public_subnets }
output "private_subnets" { value = local.private_subnets }

output "subnet_names" {
  value = values(terraform_data.subnet)[*].output.name
}

output "gateway_ips" {
  value = { for az, cidr in local.public_subnets : az => cidrhost(cidr, 1) }
}

output "tags_json" {
  value = jsonencode(local.common_tags)
}