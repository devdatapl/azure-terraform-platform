terraform {
  required_version = ">= 1.9.0" # cross-variable validation (see variables.tf) needs 1.9

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  # Partial configuration: values come from backend/<env>.hcl at init time,
  # so one root module serves every environment.
  backend "azurerm" {}
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy = false
    }
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
  # Authentication comes from ARM_* environment variables (OIDC in CI, az login locally).
  storage_use_azuread = true
}
