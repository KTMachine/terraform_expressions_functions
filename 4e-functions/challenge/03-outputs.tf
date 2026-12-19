output "all_subnet_cidrs" {
  value = sort(distinct(values(local.all_subnets)))
}

output "ingress_ports_summary" {
  value = "${length(var.ingress_ports)} ports open"
}