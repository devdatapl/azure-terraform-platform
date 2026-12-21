output "resource_group_name" {
  value = azurerm_resource_group.this.name
}

output "aks_name" {
  value = module.aks.name
}

output "aks_oidc_issuer_url" {
  description = "Input for workload-identity-zero-secrets (federated credentials)."
  value       = module.aks.oidc_issuer_url
}

output "acr_login_server" {
  value = module.registry.login_server
}

output "key_vault_name" {
  value = module.keyvault.name
}

output "key_vault_uri" {
  value = module.keyvault.vault_uri
}

output "aks_subnet_cidr" {
  value = module.network.aks_subnet_cidr
}
