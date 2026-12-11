# =================================================================
# CCGC 5502 Terraform + Ansible Project - Humber ID 2925
# Root module files: providers.tf, backend.tf, main.tf, outputs.tf
# =================================================================

# Input variables for SECRET values only.
# Real values go in terraform.tfvars (NOT committed, see .gitignore).
variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
  sensitive   = true
}

variable "windows_admin_password" {
  description = "Admin password for the Windows VM"
  type        = string
  sensitive   = true
}

variable "db_admin_password" {
  description = "Admin password for the PostgreSQL server"
  type        = string
  sensitive   = true
}

# All other settings in one place (parameterization via locals)
locals {
  humber_id = "2925"
  location  = "canadacentral"

  # Required tags (page 4 of the project PDF)
  common_tags = {
    Project        = "CCGC 5502 Automation Project"
    Name           = "maha.Al-Tuhfi"
    ExpirationDate = "2028-12-31"
    Environment    = "Lab"
  }

  rg_name = "${local.humber_id}-RG"

  # Network (Subnet 1 = Linux/web, Subnet 2 = app/DB + Windows VM)
  vnet_name                = "${local.humber_id}-VNET"
  vnet_address_space       = ["10.0.0.0/16"]
  subnet1_name             = "${local.humber_id}-SUBNET1-web"
  subnet1_address_prefixes = ["10.0.1.0/24"]
  subnet2_name             = "${local.humber_id}-SUBNET2-app"
  subnet2_address_prefixes = ["10.0.2.0/24"]

  # NSG 1 (web subnet): SSH + HTTP from the internet
  nsg1_name = "${local.humber_id}-NSG1-web"
  nsg1_rules = {
    SSH  = { port = 22, priority = 100, source = "*" }
    HTTP = { port = 80, priority = 110, source = "*" }
  }

  # NSG 2 (app/DB subnet): Windows admin + PostgreSQL only from the web subnet
  nsg2_name = "${local.humber_id}-NSG2-app"
  nsg2_rules = {
    RDP      = { port = 3389, priority = 100, source = "*" }
    WinRM    = { port = 5985, priority = 110, source = "*" }
    Postgres = { port = 5432, priority = 120, source = "10.0.1.0/24" }
  }

  # Common services
  law_name           = "${local.humber_id}-LAW"
  law_sku            = "PerGB2018"
  law_retention_days = 30
  rsv_name           = "r${local.humber_id}-RSV"
  rsv_sku            = "Standard"
  sa_name            = "${local.humber_id}commonsamaha"
  sa_tier            = "Standard"
  sa_replication     = "LRS"

  # Linux VMs
  admin_username    = "n1000${local.humber_id}"
  public_key_path   = "~/.ssh/id_rsa.pub"
  private_key_path  = "~/.ssh/id_rsa"
  extra_public_keys = ["ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDTs4R0uvyVubBh0lOZxIWdIx5qcWOeAjvOsbfATqhhY n10038753@Mssaidat"]
  linux_vm_size     = "Standard_F1als_v7"
  linux_avset_name  = "${local.humber_id}-linux-avset"
  linux_vms = {
    "${local.humber_id}-linux-vm1" = "1"
    "${local.humber_id}-linux-vm2" = "2"
    "${local.humber_id}-linux-vm3" = "3"
  }
  os_disk_caching      = "ReadWrite"
  os_disk_storage_type = "StandardSSD_LRS"

  # Windows VM
  win_vm_count  = 1
  win_vm_prefix = "${local.humber_id}-win-vm"
  win_vm_size   = "Standard_F2als_v7"
  win_image_sku = "2022-datacenter-azure-edition"

  # Data disks (Linux VMs)
  disk_size_gb      = 10
  disk_storage_type = "StandardSSD_LRS"
  disk_caching      = "ReadWrite"
  disk_lun          = 0

  # Load balancer
  lb_name          = "${local.humber_id}-LB"
  lb_pip_name      = "${local.humber_id}-LB-pip"
  lb_dns_label     = "n${local.humber_id}-lb-maha" # lowercase, unique in the region
  lb_frontend_name = "${local.humber_id}-LB-frontend"
  lb_backend_pool  = "${local.humber_id}-LB-backendpool"
  lb_probe_name    = "${local.humber_id}-LB-probe"
  lb_rule_name     = "${local.humber_id}-LB-rule-http"
  lb_probe_port    = 80
  lb_frontend_port = 80
  lb_backend_port  = 80

  # Database (cheapest Burstable SKU)
  db_server_name      = "n${local.humber_id}-pgsql-maha"
  db_database_name    = "n${local.humber_id}_appdb"
  db_version          = "16"
  db_admin_username   = "n${local.humber_id}admin"
  db_sku              = "B_Standard_B1ms"
  db_storage_mb       = 32768
  db_backup_retention = 7

  # Ansible (run by terraform_data in modules/vmlinux-2925/provisioner.tf)
  ansible_dir      = abspath("${path.root}/../ansible")
  ansible_playbook = "${local.humber_id}-playbook.yml"
}

module "rgroup" {
  source   = "./modules/rgroup-2925"
  rg_name  = local.rg_name
  location = local.location
  tags     = local.common_tags
}

module "network" {
  source                   = "./modules/network-2925"
  rg_name                  = module.rgroup.rg_name
  location                 = module.rgroup.location
  vnet_name                = local.vnet_name
  vnet_address_space       = local.vnet_address_space
  subnet1_name             = local.subnet1_name
  subnet1_address_prefixes = local.subnet1_address_prefixes
  subnet2_name             = local.subnet2_name
  subnet2_address_prefixes = local.subnet2_address_prefixes
  nsg1_name                = local.nsg1_name
  nsg1_rules               = local.nsg1_rules
  nsg2_name                = local.nsg2_name
  nsg2_rules               = local.nsg2_rules
  tags                     = local.common_tags
}

module "common" {
  source             = "./modules/common-2925"
  rg_name            = module.rgroup.rg_name
  location           = module.rgroup.location
  law_name           = local.law_name
  law_sku            = local.law_sku
  law_retention_days = local.law_retention_days
  rsv_name           = local.rsv_name
  rsv_sku            = local.rsv_sku
  sa_name            = local.sa_name
  sa_tier            = local.sa_tier
  sa_replication     = local.sa_replication
  tags               = local.common_tags
}

module "vmlinux" {
  source               = "./modules/vmlinux-2925"
  rg_name              = module.rgroup.rg_name
  location             = module.rgroup.location
  subnet_id            = module.network.subnet1_id
  boot_diag_uri        = module.common.sa_blob_endpoint
  vm_size              = local.linux_vm_size
  admin_username       = local.admin_username
  public_key_path      = local.public_key_path
  extra_public_keys    = local.extra_public_keys
  private_key_path     = local.private_key_path
  os_disk_caching      = local.os_disk_caching
  os_disk_storage_type = local.os_disk_storage_type
  image_publisher      = "Canonical"
  image_offer          = "ubuntu-24_04-lts"
  image_sku            = "server"
  image_version        = "latest"
  tags                 = local.common_tags
  avset_name           = local.linux_avset_name
  linux_vms            = local.linux_vms

  # Ansible provisioner settings
  ansible_dir      = local.ansible_dir
  ansible_playbook = local.ansible_playbook
  provisioner_depends_on = concat(
    module.datadisk.attachment_ids,
    module.loadbalancer.assoc_ids,
  )
}

module "vmwindows" {
  source               = "./modules/vmwindows-2925"
  rg_name              = module.rgroup.rg_name
  location             = module.rgroup.location
  subnet_id            = module.network.subnet2_id
  boot_diag_uri        = module.common.sa_blob_endpoint
  avset_id             = module.vmlinux.avset_id
  vm_count             = local.win_vm_count
  vm_name_prefix       = local.win_vm_prefix
  vm_size              = local.win_vm_size
  admin_username       = local.admin_username
  admin_password       = var.windows_admin_password
  os_disk_caching      = local.os_disk_caching
  os_disk_storage_type = local.os_disk_storage_type
  image_publisher      = "MicrosoftWindowsServer"
  image_offer          = "WindowsServer"
  image_sku            = local.win_image_sku
  image_version        = "latest"
  tags                 = local.common_tags
}

module "datadisk" {
  source            = "./modules/datadisk-2925"
  rg_name           = module.rgroup.rg_name
  location          = module.rgroup.location
  disk_size_gb      = local.disk_size_gb
  disk_storage_type = local.disk_storage_type
  disk_caching      = local.disk_caching
  lun               = local.disk_lun
  tags              = local.common_tags
  vm_ids            = module.vmlinux.vm_ids
}

module "loadbalancer" {
  source            = "./modules/loadbalancer-2925"
  rg_name           = module.rgroup.rg_name
  location          = module.rgroup.location
  lb_name           = local.lb_name
  lb_pip_name       = local.lb_pip_name
  domain_name_label = local.lb_dns_label
  frontend_name     = local.lb_frontend_name
  backend_pool_name = local.lb_backend_pool
  probe_name        = local.lb_probe_name
  probe_port        = local.lb_probe_port
  rule_name         = local.lb_rule_name
  frontend_port     = local.lb_frontend_port
  backend_port      = local.lb_backend_port
  nic_ids           = module.vmlinux.nic_ids
  ipconfig_names    = module.vmlinux.ipconfig_names
  tags              = local.common_tags
}

module "database" {
  source                = "./modules/database-2925"
  rg_name               = module.rgroup.rg_name
  location              = module.rgroup.location
  db_name               = local.db_server_name
  database_name         = local.db_database_name
  db_version            = local.db_version
  admin_username        = local.db_admin_username
  admin_password        = var.db_admin_password
  sku_name              = local.db_sku
  storage_mb            = local.db_storage_mb
  backup_retention_days = local.db_backup_retention
  tags                  = local.common_tags
}
