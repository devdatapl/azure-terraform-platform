# Offline tests: mocked providers, no Azure credentials, no cost.
# Run with: terraform -chdir=live init -backend=false && terraform -chdir=live test

mock_provider "azurerm" {}
mock_provider "random" {}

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
