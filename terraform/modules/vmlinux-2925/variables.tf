variable "rg_name" {
  type = string
}

variable "location" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "boot_diag_uri" {
  type = string
}

variable "linux_vms" {
  description = "VM name => availability zone"
  type        = map(string)
}

variable "vm_size" {
  type = string
}

variable "admin_username" {
  type = string
}

variable "public_key_path" {
  type = string
}

variable "private_key_path" {
  type = string
}

variable "os_disk_caching" {
  type = string
}

variable "os_disk_storage_type" {
  type = string
}

variable "image_publisher" {
  type = string
}

variable "image_offer" {
  type = string
}

variable "image_sku" {
  type = string
}

variable "image_version" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "avset_name" {
  type = string
}
variable "fault_domain_count" {
  type    = number
  default = 2
}

variable "update_domain_count" {
  type    = number
  default = 5
}

variable "pip_allocation_method" {
  type    = string
  default = "Static"
}

variable "pip_sku" {
  type    = string
  default = "Standard"
}

variable "dns_label_prefix" {
  type    = string
  default = "n"
}

variable "private_ip_allocation" {
  type    = string
  default = "Dynamic"
}

variable "extra_public_keys" {
  description = "Extra SSH public keys (as text) for team members"
  type        = list(string)
  default     = []
}

# ----- Ansible provisioner -----
variable "ansible_dir" {
  description = "Folder that holds ansible.cfg, the playbook and the roles"
  type        = string
}

variable "ansible_playbook" {
  description = "Playbook file name, e.g. 2925-playbook.yml"
  type        = string
}

variable "ansible_requirements" {
  description = "Collections file installed before the playbook runs"
  type        = string
  default     = "requirements.yml"
}

variable "provisioner_depends_on" {
  description = "IDs the provisioner must wait for (data disk attachments, LB pool links)"
  type        = list(string)
  default     = []
}
