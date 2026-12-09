variable "rg_name" {
  type = string
}

variable "location" {
  type = string
}

variable "db_name" {
  type = string
}

variable "db_version" {
  type = string
}

variable "admin_username" {
  type = string
}

variable "admin_password" {
  type      = string
  sensitive = true
}

variable "sku_name" {
  type = string
}

variable "storage_mb" {
  type = number
}

variable "backup_retention_days" {
  type = number
}

variable "tags" {
  type = map(string)
}
variable "database_name" {
  type = string
}

variable "database_charset" {
  type    = string
  default = "UTF8"
}

variable "database_collation" {
  type    = string
  default = "en_US.utf8"
}
