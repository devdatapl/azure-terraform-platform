# Offline tests: mocked providers, no Azure credentials, no cost.
# Run with: terraform -chdir=live init -backend=false && terraform -chdir=live test

# Mocked values must still pass the provider's own validation (UUID format),
# otherwise random mock strings fail before any assertion runs.
mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id       = "00000000-0000-0000-0000-000000000001"
      object_id       = "00000000-0000-0000-0000-000000000002"
      client_id       = "00000000-0000-0000-0000-000000000003"
      subscription_id = "00000000-0000-0000-0000-000000000004"
    }
  }
}
mock_provider "random" {}

# Computed blocks such as kubelet_identity are empty in a mocked plan, so the
# AcrPull role assignment could not index them. Override them during plan.
override_resource {
  target          = module.aks.azurerm_kubernetes_cluster.this
  override_during = plan
  values = {
    id              = "/subscriptions/00000000-0000-0000-0000-000000000004/resourceGroups/rg-shop-dev/providers/Microsoft.ContainerService/managedClusters/aks-shop-dev"
    oidc_issuer_url = "https://example.invalid/oidc/"
    kubelet_identity = [{
      client_id                 = "00000000-0000-0000-0000-000000000005"
      object_id                 = "00000000-0000-0000-0000-000000000006"
      user_assigned_identity_id = "/subscriptions/00000000-0000-0000-0000-000000000004/resourceGroups/rg-shop-dev/providers/Microsoft.ManagedIdentity/userAssignedIdentities/aks-shop-dev-agentpool"
    }]
  }
}

variables {
  environment   = "dev"
  address_space = "10.10.0.0/16"
}

run "dev_naming_and_subnets" {
  command = plan

  assert {
    condition     = azurerm_resource_group.this.name == "rg-shop-dev"
    error_message = "Resource group naming convention changed."
  }

  assert {
    condition     = module.network.aks_subnet_cidr == "10.10.0.0/20"
    error_message = "AKS subnet must be the first /20 of the VNet."
  }

  assert {
    condition     = azurerm_resource_group.this.tags["managed_by"] == "terraform"
    error_message = "Mandatory tags missing."
  }
}

run "prod_without_private_cluster_is_rejected" {
  command = plan

  variables {
    environment                = "prod"
    address_space              = "10.20.0.0/16"
    private_cluster_enabled    = false
    enable_private_endpoints   = true
    key_vault_purge_protection = true
    acr_sku                    = "Premium"
  }

  expect_failures = [var.private_cluster_enabled]
}

run "prod_without_purge_protection_is_rejected" {
  command = plan

  variables {
    environment                = "prod"
    address_space              = "10.20.0.0/16"
    private_cluster_enabled    = true
    enable_private_endpoints   = true
    key_vault_purge_protection = false
    acr_sku                    = "Premium"
  }

  expect_failures = [var.key_vault_purge_protection]
}
