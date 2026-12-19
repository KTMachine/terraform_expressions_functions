# Locals
locals {
  name_prefix = "challenge"
  public_subnets = {
    for i, az in var.azs : az => cidrsubnet(var.vpc_cidr, 8, i)
  }

  private_subnets = {
    for i, az in var.azs : az => cidrsubnet(var.vpc_cidr, 8, i + 10)
  }

  all_subnets = merge(
    { for az, c in local.public_subnets : "pub-${az}" => c },
    { for az, c in local.private_subnets : "priv-${az}" => c }
  )
}