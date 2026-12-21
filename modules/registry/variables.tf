variable "name" {
  description = "Globally unique registry name, alphanumeric only."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9]{5,50}$", var.name))
    error_message = "ACR names must be 5-50 alphanumeric characters."
  }
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "sku" {
  type    = string
  default = "Basic"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku)
    error_message = "sku must be Basic, Standard or Premium."
  }
}

variable "public_network_access_enabled" {
  type    = bool
  default = true
}

variable "zone_redundancy_enabled" {
  type    = bool
  default = false
}

variable "untagged_retention_days" {
  description = "Delete untagged manifests after N days (Premium only)."
  type        = number
  default     = 7
}

variable "enable_private_endpoint" {
  description = "Private endpoints require the Premium SKU."
  type        = bool
  default     = false

  validation {
    condition     = !var.enable_private_endpoint || var.sku == "Premium"
    error_message = "Private endpoints on ACR require sku = Premium."
  }
}

variable "private_endpoint_subnet_id" {
  type    = string
  default = null
}

variable "private_dns_zone_id" {
  type    = string
  default = null
}

variable "tags" {
  type    = map(string)
  default = {}
}
