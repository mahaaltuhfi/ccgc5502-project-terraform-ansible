# ONE terraform_data that runs the Ansible playbook against ALL Linux VMs
# after the VMs, data disks and load balancer pool links exist.
resource "terraform_data" "ansible" {
  # Run Ansible again if any Linux VM is replaced
  triggers_replace = [for k in sort(keys(var.linux_vms)) : azurerm_linux_virtual_machine.vm[k].id]

  # Wait for the data disks and LB links (passed in from the root module)
  input = var.provisioner_depends_on

  depends_on = [
    azurerm_linux_virtual_machine.vm,
    azurerm_virtual_machine_extension.network_watcher,
    azurerm_virtual_machine_extension.azure_monitor,
  ]

  provisioner "local-exec" {
    working_dir = var.ansible_dir
    environment = {
      ANSIBLE_HOST_KEY_CHECKING = "False"
    }
    # inventory = "IP1,IP2,IP3," (VM1, VM2, VM3 in order); the last comma is needed
    command = "(ansible-galaxy collection install -r ${var.ansible_requirements} || true) && ansible-playbook -i '${join(",", [for k in sort(keys(var.linux_vms)) : azurerm_public_ip.pip[k].ip_address])},' -u ${var.admin_username} --private-key ${var.private_key_path} ${var.ansible_playbook}"
  }
}
