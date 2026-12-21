output "vnet_id" {
  value = azurerm_virtual_network.this.id
}

output "aks_subnet_id" {
  value = azurerm_subnet.aks.id
}

output "aks_subnet_cidr" {
  value = one(azurerm_subnet.aks.address_prefixes)
}

output "private_endpoint_subnet_id" {
  value = azurerm_subnet.private_endpoints.id
}

output "private_dns_zone_ids" {
  description = "Map alias -> private DNS zone ID."
  value       = { for k, z in azurerm_private_dns_zone.this : k => z.id }
}
