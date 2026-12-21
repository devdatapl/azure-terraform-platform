variable "project" {
  description = "Short project name used in resource names."
  type        = string
  default     = "shop"

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,9}$", var.project))
    error_message = "project must be 2-10 lowercase alphanumeric characters (it ends up in ACR and Key Vault names)."
  }
}

variable "environment" {
  type = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be dev or prod."
  }
}

variable "location" {
  type    = string
  default = "germanywestcentral"
}

variable "address_space" {
  type = string
}

variable "kubernetes_version" {
  type    = string
  default = null
}

variable "aks_sku_tier" {
  type    = string
  default = "Free"
}

variable "private_cluster_enabled" {
  type    = bool
  default = false

  # Guardrail: production must never get a public API server by accident.
  validation {
    condition     = var.environment != "prod" || var.private_cluster_enabled
    error_message = "prod requires private_cluster_enabled = true."
  }
}

variable "zones" {
  type    = list(string)
  default = []
}

variable "system_node_vm_size" {
  type    = string
  default = "Standard_D2s_v5"
}

variable "user_node_vm_size" {
  type    = string
  default = "Standard_D4s_v5"
}

variable "user_node_min_count" {
  type    = number
  default = 1
}

variable "user_node_max_count" {
  type    = number
  default = 3
}

variable "acr_sku" {
  type    = string
  default = "Basic"
}

variable "enable_private_endpoints" {
  description = "Private endpoints for ACR and Key Vault; also disables their public access."
  type        = bool
  default     = false

  validation {
    condition     = var.environment != "prod" || var.enable_private_endpoints
    error_message = "prod requires enable_private_endpoints = true."
  }
}

variable "key_vault_purge_protection" {
  type    = bool
  default = false

  validation {
    condition     = var.environment != "prod" || var.key_vault_purge_protection
    error_message = "prod requires key_vault_purge_protection = true."
  }
}

variable "admin_group_object_ids" {
  description = "Entra ID groups for cluster-admin and Key Vault administration."
  type        = list(string)
  default     = []
}

variable "log_retention_days" {
  type    = number
  default = 30
}

variable "tags" {
  type    = map(string)
  default = {}
}
