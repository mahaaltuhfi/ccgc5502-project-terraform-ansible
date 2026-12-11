output "disk_names" {
  value = [for d in azurerm_managed_disk.disk : d.name]
}

output "attachment_ids" {
  value = [for a in azurerm_virtual_machine_data_disk_attachment.attach : a.id]
}
