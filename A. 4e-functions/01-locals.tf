# Locals

locals {
  name_prefix   = lower(join("-", [var.project, var.env]))
  instance_type = lookup({ dev = "t3.micro", prod = "t3.large" }, var.env, "t3.small")
  az_count      = var.env == "prod" ? 3 : 2
  azs           = slice(var.azs, 0, local.az_count)

  public_subnets  = { for i, az in local.azs : az => cidrsubnet(var.vpc_cidr, 8, i) }
  private_subnets = { for i, az in local.azs : az => cidrsubnet(var.vpc_cidr, 8, i + 10) }

  common_tags = merge(
    { Project = var.project, Env = var.env, ManagedBy = "terraform" },
    var.extra_tags
  )
}