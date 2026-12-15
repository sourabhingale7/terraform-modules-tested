provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "network" {
  name     = "rg-network-demo"
  location = "uksouth"
}

module "vnet" {
  source = "../../"

  name                = "vnet-demo-uks"
  resource_group_name = azurerm_resource_group.network.name
  location            = azurerm_resource_group.network.location
  address_space       = ["10.10.0.0/16"]

  subnets = {
    aks = {
      address_prefix = "10.10.0.0/20"
    }
    app = {
      address_prefix = "10.10.16.0/24"
      allowed_inbound = [{
        name                    = "AllowHttpsFromFrontDoor"
        priority                = 100
        protocol                = "Tcp"
        source_address_prefix   = "AzureFrontDoor.Backend"
        destination_port_ranges = ["443"]
      }]
    }
    private-endpoints = {
      address_prefix                    = "10.10.17.0/24"
      private_endpoint_network_policies = "Enabled"
    }
  }

  tags = { Environment = "dev" }
}

output "subnet_ids" {
  description = "Subnet IDs keyed by name."
  value       = module.vnet.subnet_ids
}
