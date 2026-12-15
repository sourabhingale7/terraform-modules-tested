mock_provider "azurerm" {
  mock_resource "azurerm_storage_account" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Storage/storageAccounts/mock"
    }
  }
}

variables {
  name                = "sttestsecure01"
  resource_group_name = "rg-test"
  location            = "uksouth"
  containers          = ["raw", "curated"]
}

run "secure_transport_and_auth" {
  command = plan

  assert {
    condition     = azurerm_storage_account.this.min_tls_version == "TLS1_2" && azurerm_storage_account.this.https_traffic_only_enabled
    error_message = "HTTPS-only with TLS 1.2 is required."
  }

  assert {
    condition     = azurerm_storage_account.this.shared_access_key_enabled == false
    error_message = "Shared keys must be disabled so only Entra ID auth works."
  }

  assert {
    condition     = azurerm_storage_account.this.allow_nested_items_to_be_public == false
    error_message = "Anonymous blob access must be off."
  }

  assert {
    condition     = azurerm_storage_account.this.local_user_enabled == false
    error_message = "SFTP/local users must be disabled."
  }
}

run "firewall_default_deny" {
  command = plan

  assert {
    condition     = azurerm_storage_account.this.network_rules[0].default_action == "Deny"
    error_message = "Storage firewall must default to Deny."
  }
}

run "data_protection" {
  command = plan

  assert {
    condition     = azurerm_storage_account.this.blob_properties[0].versioning_enabled
    error_message = "Blob versioning must be on."
  }

  assert {
    condition     = azurerm_storage_account.this.infrastructure_encryption_enabled
    error_message = "Double encryption should be on."
  }
}

run "containers_private" {
  command = plan

  assert {
    condition     = length(azurerm_storage_container.this) == 2 && alltrue([for c in azurerm_storage_container.this : c.container_access_type == "private"])
    error_message = "All containers must be private."
  }
}

run "private_endpoint_disables_public_network" {
  command = plan

  variables {
    private_endpoint_subnet_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/virtualNetworks/vnet/subnets/pe"
  }

  assert {
    condition     = azurerm_storage_account.this.public_network_access_enabled == false && length(azurerm_private_endpoint.blob) == 1
    error_message = "With a private endpoint, public network access must be off."
  }
}

run "rejects_bad_name" {
  command = plan

  variables {
    name = "Bad-Name"
  }

  expect_failures = [var.name]
}
