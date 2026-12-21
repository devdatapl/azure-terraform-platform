variable "name" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "tenant_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "acr_id" {
  type = string
}

variable "kubernetes_version" {
  description = "Minor version (e.g. \"1.33\"). null = AKS default. Patches are applied by the upgrade channel."
  type        = string
  default     = null
}

variable "sku_tier" {
  description = "Free for dev; Standard gives the API server an uptime SLA."
  type        = string
  default     = "Free"

  validation {
    condition     = contains(["Free", "Standard", "Premium"], var.sku_tier)
    error_message = "sku_tier must be Free, Standard or Premium."
  }
}

variable "private_cluster_enabled" {
  type    = bool
  default = false
}

variable "admin_group_object_ids" {
  description = "Entra ID groups with cluster-admin. Groups, not users, so access follows joiner/leaver processes."
  type        = list(string)
  default     = []
}

variable "zones" {
  type    = list(string)
  default = []
}

variable "system_node_vm_size" {
  type    = string
  default = "Standard_D2s_v5"
}

variable "system_node_min_count" {
  type    = number
  default = 1
}

variable "system_node_max_count" {
  type    = number
  default = 2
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

  validation {
    condition     = var.user_node_max_count >= var.user_node_min_count
    error_message = "user_node_max_count must be >= user_node_min_count."
  }
}

variable "pod_cidr" {
  type    = string
  default = "192.168.0.0/16"
}

variable "service_cidr" {
  type    = string
  default = "172.16.0.0/16"
}

variable "log_retention_days" {
  type    = number
  default = 30
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "host_encryption_enabled" {
  description = "Encrypt temp disks and caches on the host. Requires the EncryptionAtHost feature to be registered on the subscription."
  type        = bool
  default     = true
}
