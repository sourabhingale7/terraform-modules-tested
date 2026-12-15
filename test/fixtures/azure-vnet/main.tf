terraform {
  required_version = ">= 1.7.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.0, < 5.0"
    }
  }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}

variable "suffix" {
  description = "Random suffix for unique names."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

resource "azurerm_resource_group" "test" {
  name     = "rg-terratest-${var.suffix}"
  location = var.location
  tags     = { Purpose = "terratest" }
}

module "vnet" {
  source = "../../../modules/azure-vnet"

  name                = "vnet-it-${var.suffix}"
  resource_group_name = azurerm_resource_group.test.name
  location            = azurerm_resource_group.test.location
  address_space       = ["10.99.0.0/16"]

  subnets = {
    app  = { address_prefix = "10.99.1.0/24" }
    data = { address_prefix = "10.99.2.0/24" }
  }
}

output "subnet_ids" {
  description = "Subnet IDs."
  value       = module.vnet.subnet_ids
}

output "nsg_ids" {
  description = "NSG IDs."
  value       = module.vnet.nsg_ids
}
