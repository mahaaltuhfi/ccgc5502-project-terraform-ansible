output "resource_group_name" {
  value = module.rgroup.rg_name
}

output "vnet_name" {
  value = module.network.vnet_name
}

output "subnet1_name" {
  value = module.network.subnet1_name
}

output "subnet2_name" {
  value = module.network.subnet2_name
}

output "subnet2_id" {
  value = module.network.subnet2_id
}

output "nsg1_name" {
  value = module.network.nsg1_name
}

output "nsg2_name" {
  value = module.network.nsg2_name
}

output "log_analytics_workspace_name" {
  value = module.common.law_name
}

output "recovery_services_vault_name" {
  value = module.common.rsv_name
}

output "storage_account_name" {
  value = module.common.sa_name
}

output "linux_hostnames" {
  value = module.vmlinux.hostnames
}

output "linux_fqdns" {
  value = module.vmlinux.fqdns
}

output "linux_private_ips" {
  value = module.vmlinux.private_ips
}

output "linux_public_ips" {
  value = module.vmlinux.public_ips
}

output "windows_hostnames" {
  value = module.vmwindows.hostnames
}

output "windows_fqdns" {
  value = module.vmwindows.fqdns
}

output "windows_private_ips" {
  value = module.vmwindows.private_ips
}

output "windows_public_ips" {
  value = module.vmwindows.public_ips
}

output "data_disk_names" {
  value = module.datadisk.disk_names
}

output "load_balancer_name" {
  value = module.loadbalancer.lb_name
}

output "load_balancer_public_ip" {
  value = module.loadbalancer.lb_public_ip
}

output "database_name" {
  value = module.database.db_name
}

output "database_fqdn" {
  value = module.database.db_fqdn
}

# Open http://<this value> in the browser for the Phase V video
output "load_balancer_fqdn" {
  value = module.loadbalancer.lb_fqdn
}
