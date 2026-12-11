variable "rg_name" {
  type = string
}

variable "location" {
  type = string
}

variable "vnet_name" {
  type = string
}

variable "vnet_address_space" {
  type = list(string)
}

variable "subnet1_name" {
  type = string
}

variable "subnet1_address_prefixes" {
  type = list(string)
}

variable "subnet2_name" {
  type = string
}

variable "subnet2_address_prefixes" {
  type = list(string)
}

variable "nsg1_name" {
  type = string
}

variable "nsg2_name" {
  type = string
}

variable "nsg1_rules" {
  description = "NSG 1 inbound rules: name => port, priority, source"
  type = map(object({
    port     = number
    priority = number
    source   = string
  }))
}

variable "nsg2_rules" {
  description = "NSG 2 inbound rules: name => port, priority, source"
  type = map(object({
    port     = number
    priority = number
    source   = string
  }))
}

variable "rule_direction" {
  type    = string
  default = "Inbound"
}

variable "rule_access" {
  type    = string
  default = "Allow"
}

variable "rule_protocol" {
  type    = string
  default = "Tcp"
}

variable "tags" {
  type = map(string)
}
