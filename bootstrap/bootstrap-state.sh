#!/usr/bin/env bash
# Creates the remote-state storage once per subscription.
#
# Chicken-and-egg: Terraform cannot store its own backend in a backend that does
# not exist yet, so this one-off step is a script rather than Terraform code.
#
# Usage: ./bootstrap-state.sh [location]
set -euo pipefail

LOCATION="${1:-germanywestcentral}"
RG="rg-tfstate"
SA="sttfstate$(openssl rand -hex 3)"
CONTAINER="tfstate"

echo "Creating ${RG}/${SA} in ${LOCATION}"

az group create --name "$RG" --location "$LOCATION" --output none

# Shared-key access disabled: only Entra ID identities with a data-plane role can read state.
az storage account create \
  --name "$SA" \
  --resource-group "$RG" \
  --location "$LOCATION" \
  --sku Standard_ZRS \
  --kind StorageV2 \
  --min-tls-version TLS1_2 \
  --allow-blob-public-access false \
  --allow-shared-key-access false \
  --output none

# Versioning + soft delete: a corrupted or deleted state file can be restored.
az storage account blob-service-properties update \
  --account-name "$SA" \
  --resource-group "$RG" \
  --enable-versioning true \
  --enable-delete-retention true \
  --delete-retention-days 30 \
  --output none

az storage container create \
  --name "$CONTAINER" \
  --account-name "$SA" \
  --auth-mode login \
  --output none

# Prevent accidental deletion of the whole state account.
az lock create \
  --name "do-not-delete-tfstate" \
  --resource-group "$RG" \
  --lock-type CanNotDelete \
  --output none

echo
echo "Done. Put this into live/backend/*.hcl:"
echo "  storage_account_name = \"${SA}\""
