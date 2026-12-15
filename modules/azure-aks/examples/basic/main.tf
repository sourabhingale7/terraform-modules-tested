provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "aks" {
  name     = "rg-aks-demo"
  location = "uksouth"
}

resource "azurerm_log_analytics_workspace" "aks" {
  name                = "law-aks-demo"
  resource_group_name = azurerm_resource_group.aks.name
  location            = azurerm_resource_group.aks.location
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

module "vnet" {
  source = "../../../azure-vnet"

  name                = "vnet-aks-demo"
  resource_group_name = azurerm_resource_group.aks.name
  location            = azurerm_resource_group.aks.location
  address_space       = ["10.20.0.0/16"]

  subnets = {
    aks = { address_prefix = "10.20.0.0/22" }
  }
}

module "aks" {
  source = "../../"

  name                       = "aks-demo-uks"
  resource_group_name        = azurerm_resource_group.aks.name
  location                   = azurerm_resource_group.aks.location
  subnet_id                  = module.vnet.subnet_ids["aks"]
  sku_tier                   = "Free"
  private_cluster_enabled    = false
  log_analytics_workspace_id = azurerm_log_analytics_workspace.aks.id

  # Replace with your own public IP; never 0.0.0.0/0.
  api_server_authorized_ip_ranges = ["203.0.113.10/32"]
  admin_group_object_ids          = ["00000000-0000-0000-0000-000000000000"]

  system_node_pool = {
    vm_size   = "Standard_D2s_v5"
    min_count = 1
    max_count = 2
  }

  user_node_pools = {
    apps = {
      vm_size   = "Standard_D4s_v5"
      min_count = 1
      max_count = 3
    }
  }
}

output "get_credentials" {
  description = "Command to fetch AKS credentials."
  value       = "az aks get-credentials -g ${azurerm_resource_group.aks.name} -n ${module.aks.cluster_name} && kubelogin convert-kubeconfig -l azurecli"
}
