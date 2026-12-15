provider "azurerm" {
  features {}
  storage_use_azuread = true
}

resource "azurerm_resource_group" "data" {
  name     = "rg-data-demo"
  location = "uksouth"
}

module "storage" {
  source = "../../"

  name                = "stdemosecure001"
  resource_group_name = azurerm_resource_group.data.name
  location            = azurerm_resource_group.data.location
  containers          = ["raw", "curated"]

  # Your public IP so Terraform can manage containers through the firewall.
  allowed_ip_ranges = ["203.0.113.10"]

  tags = { Environment = "dev" }
}
