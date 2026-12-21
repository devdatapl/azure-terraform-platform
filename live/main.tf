data "azurerm_client_config" "current" {}

# Short random suffix: ACR and Key Vault names are global across all of Azure.
resource "random_string" "suffix" {
  length  = 4
  lower   = true
  upper   = false
  numeric = true
  special = false
}

locals {
  name = "${var.project}-${var.environment}"
  tags = merge(var.tags, {
    environment = var.environment
    project     = var.project
    managed_by  = "terraform"
    repository  = "azure-terraform-platform"
  })
}

resource "azurerm_resource_group" "this" {
  name     = "rg-${local.name}"
  location = var.location
  tags     = local.tags
}

module "network" {
  source              = "../modules/network"
  name                = local.name
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  address_space       = var.address_space
  tags                = local.tags
}

module "registry" {
  source                        = "../modules/registry"
  name                          = "acr${var.project}${var.environment}${random_string.suffix.result}"
  location                      = var.location
  resource_group_name           = azurerm_resource_group.this.name
  sku                           = var.acr_sku
  zone_redundancy_enabled       = length(var.zones) > 1
  public_network_access_enabled = !var.enable_private_endpoints
  enable_private_endpoint       = var.enable_private_endpoints
  private_endpoint_subnet_id    = module.network.private_endpoint_subnet_id
  private_dns_zone_id           = module.network.private_dns_zone_ids["acr"]
  tags                          = local.tags
}

module "keyvault" {
  source                        = "../modules/keyvault"
  name                          = "kv-${local.name}-${random_string.suffix.result}"
  location                      = var.location
  resource_group_name           = azurerm_resource_group.this.name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  purge_protection_enabled      = var.key_vault_purge_protection
  public_network_access_enabled = !var.enable_private_endpoints
  administrator_object_ids      = var.admin_group_object_ids
  enable_private_endpoint       = var.enable_private_endpoints
  private_endpoint_subnet_id    = module.network.private_endpoint_subnet_id
  private_dns_zone_id           = module.network.private_dns_zone_ids["keyvault"]
  tags                          = local.tags
}

module "aks" {
  source                  = "../modules/aks"
  name                    = local.name
  location                = var.location
  resource_group_name     = azurerm_resource_group.this.name
  tenant_id               = data.azurerm_client_config.current.tenant_id
  subnet_id               = module.network.aks_subnet_id
  acr_id                  = module.registry.id
  kubernetes_version      = var.kubernetes_version
  sku_tier                = var.aks_sku_tier
  private_cluster_enabled = var.private_cluster_enabled
  admin_group_object_ids  = var.admin_group_object_ids
  zones                   = var.zones
  system_node_vm_size     = var.system_node_vm_size
  user_node_vm_size       = var.user_node_vm_size
  user_node_min_count     = var.user_node_min_count
  user_node_max_count     = var.user_node_max_count
  log_retention_days      = var.log_retention_days
  tags                    = local.tags
}
