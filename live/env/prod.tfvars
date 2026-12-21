# prod: zone-redundant, private API server and private endpoints.
environment   = "prod"
address_space = "10.20.0.0/16"

aks_sku_tier            = "Standard"
private_cluster_enabled = true
zones                   = ["1", "2", "3"]

system_node_vm_size = "Standard_D4s_v5"
user_node_vm_size   = "Standard_D4s_v5"
user_node_min_count = 3
user_node_max_count = 10

acr_sku                    = "Premium"
enable_private_endpoints   = true
key_vault_purge_protection = true
log_retention_days         = 90

# admin_group_object_ids = ["<entra-group-object-id>"]
