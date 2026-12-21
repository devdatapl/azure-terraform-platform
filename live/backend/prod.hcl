resource_group_name  = "rg-tfstate"
storage_account_name = "sttfstateCHANGEME" # output of bootstrap/bootstrap-state.sh
container_name       = "tfstate"
key                  = "platform/prod.tfstate"
use_azuread_auth     = true
