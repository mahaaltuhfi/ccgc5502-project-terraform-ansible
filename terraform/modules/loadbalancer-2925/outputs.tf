output "lb_name" {
  value = azurerm_lb.lb.name
}

output "lb_public_ip" {
  value = azurerm_public_ip.lb_pip.ip_address
}

output "lb_fqdn" {
  value = azurerm_public_ip.lb_pip.fqdn
}

output "assoc_ids" {
  value = [for a in azurerm_network_interface_backend_address_pool_association.assoc : a.id]
}
