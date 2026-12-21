# dev: cheapest setup that still matches prod's architecture.
environment   = "dev"
address_space = "10.10.0.0/16"

aks_sku_tier            = "Free"
private_cluster_enabled = false
zones                   = []

system_node_vm_size = "Standard_D2s_v5"
user_node_vm_size   = "Standard_D2s_v5"
user_node_min_count = 1
user_node_max_count = 2

acr_sku                    = "Basic"
enable_private_endpoints   = false
key_vault_purge_protection = false
log_retention_days         = 30

# admin_group_object_ids = ["<entra-group-object-id>"]
