locals {
  common_tags = {
    Project        = "CCGC 5502 Terraform Project"
    Name           = "maha.Al-Tuhfi"
    ExpirationDate = "2027-12-31"
    Environment    = "Learning"
  }
}

module "rgroup" {
  source   = "./modules/rgroup-2925"
  rg_name  = "2925-RG"
  location = "canadacentral"
  tags     = local.common_tags
}
module "network" {
  source                  = "./modules/network-2925"
  rg_name                 = module.rgroup.rg_name
  location                = module.rgroup.location
  vnet_name               = "2925-VNET"
  vnet_address_space      = ["10.0.0.0/16"]
  subnet_name             = "2925-SUBNET"
  subnet_address_prefixes = ["10.0.1.0/24"]
  nsg_name                = "2925-NSG"
  tags                    = local.common_tags

  inbound_rules = {
    SSH   = { port = 22, priority = 100 }
    RDP   = { port = 3389, priority = 110 }
    WinRM = { port = 5985, priority = 120 }
    HTTP  = { port = 80, priority = 130 }
  }
}

module "common" {
  source             = "./modules/common-2925"
  rg_name            = module.rgroup.rg_name
  location           = module.rgroup.location
  law_name           = "2925-LAW"
  law_sku            = "PerGB2018"
  law_retention_days = 30
  rsv_name           = "r2925-RSV"
  rsv_sku            = "Standard"
  sa_name            = "2925commonsamaha"
  sa_tier            = "Standard"
  sa_replication     = "LRS"
  tags               = local.common_tags
}

module "vmlinux" {
  source               = "./modules/vmlinux-2925"
  rg_name              = module.rgroup.rg_name
  location             = module.rgroup.location
  subnet_id            = module.network.subnet_id
  boot_diag_uri        = module.common.sa_blob_endpoint
  vm_size              = "Standard_F1als_v7"
  admin_username       = "n10002925"
  public_key_path      = "~/.ssh/id_rsa.pub"
  extra_public_keys    = ["ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDTs4R0uvyVubBh0lOZxIWdIx5qcWOeAjvOsbfATqhhY n10038753@Mssaidat"]
  private_key_path     = "~/.ssh/id_rsa"
  os_disk_caching      = "ReadWrite"
  os_disk_storage_type = "StandardSSD_LRS"
  image_publisher      = "Canonical"
  image_offer          = "ubuntu-24_04-lts"
  image_sku            = "server"
  image_version        = "latest"
  tags                 = local.common_tags
  avset_name           = "2925-linux-avset"
  linux_vms = {
    "2925-linux-vm1" = "1"
    "2925-linux-vm2" = "2"
    "2925-linux-vm3" = "3"
  }
}

module "vmwindows" {
  source               = "./modules/vmwindows-2925"
  rg_name              = module.rgroup.rg_name
  location             = module.rgroup.location
  subnet_id            = module.network.subnet_id
  boot_diag_uri        = module.common.sa_blob_endpoint
  avset_id             = module.vmlinux.avset_id
  vm_count             = 1
  vm_name_prefix       = "2925-win-vm"
  vm_size              = "Standard_F2als_v7"
  admin_username       = "n10002925"
  admin_password       = "Humber@2925Pass!"
  os_disk_caching      = "ReadWrite"
  os_disk_storage_type = "StandardSSD_LRS"
  image_publisher      = "MicrosoftWindowsServer"
  image_offer          = "WindowsServer"
  image_sku            = "2022-datacenter-azure-edition"
  image_version        = "latest"
  tags                 = local.common_tags
}

module "datadisk" {
  source            = "./modules/datadisk-2925"
  rg_name           = module.rgroup.rg_name
  location          = module.rgroup.location
  disk_size_gb      = 10
  disk_storage_type = "StandardSSD_LRS"
  disk_caching      = "ReadWrite"
  lun               = 0
  tags              = local.common_tags

  vm_ids = module.vmlinux.vm_ids
}

module "loadbalancer" {
  source            = "./modules/loadbalancer-2925"
  rg_name           = module.rgroup.rg_name
  location          = module.rgroup.location
  lb_name           = "2925-LB"
  lb_pip_name       = "2925-LB-pip"
  frontend_name     = "2925-LB-frontend"
  backend_pool_name = "2925-LB-backendpool"
  probe_name        = "2925-LB-probe"
  probe_port        = 80
  rule_name         = "2925-LB-rule-http"
  frontend_port     = 80
  backend_port      = 80
  nic_ids           = module.vmlinux.nic_ids
  ipconfig_names    = module.vmlinux.ipconfig_names
  tags              = local.common_tags
}

module "database" {
  source                = "./modules/database-2925"
  rg_name               = module.rgroup.rg_name
  location              = module.rgroup.location
  db_name               = "n2925-pgsql-maha"
  database_name         = "n2925_appdb"
  db_version            = "16"
  admin_username        = "n2925admin"
  admin_password        = "Humber@2925Db!"
  sku_name              = "B_Standard_B1ms"
  storage_mb            = 32768
  backup_retention_days = 7
  tags                  = local.common_tags
}