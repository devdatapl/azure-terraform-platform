variable "name" {
  description = "Name stem, e.g. shop-dev."
  type        = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "address_space" {
  description = "VNet address space. Must be a /16 so the subnet maths in main.tf holds."
  type        = string

  validation {
    condition     = can(cidrhost(var.address_space, 0)) && endswith(var.address_space, "/16")
    error_message = "address_space must be a valid /16 CIDR block, e.g. 10.10.0.0/16."
  }
}

variable "private_dns_zones" {
  description = "Private DNS zones to create and link, keyed by a short alias."
  type        = map(string)
  default = {
    acr      = "privatelink.azurecr.io"
    keyvault = "privatelink.vaultcore.azure.net"
  }
}

variable "tags" {
  type    = map(string)
  default = {}
}
