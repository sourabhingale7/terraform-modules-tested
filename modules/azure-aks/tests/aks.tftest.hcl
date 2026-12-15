mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = { tenant_id = "00000000-0000-0000-0000-000000000001" }
  }
  mock_resource "azurerm_user_assigned_identity" {
    defaults = {
      id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/mock"
      principal_id = "00000000-0000-0000-0000-000000000002"
    }
  }
  mock_resource "azurerm_kubernetes_cluster" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.ContainerService/managedClusters/mock"
    }
  }
}

variables {
  name                = "aks-test"
  resource_group_name = "rg-test"
  location            = "uksouth"
  subnet_id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/virtualNetworks/vnet/subnets/aks"
}

run "private_cluster_with_entra_only_auth" {
  command = plan

  assert {
    condition     = azurerm_kubernetes_cluster.this.private_cluster_enabled
    error_message = "Cluster must be private by default."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.local_account_disabled
    error_message = "Local admin kubeconfig must be disabled."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.azure_active_directory_role_based_access_control[0].azure_rbac_enabled
    error_message = "Azure RBAC for Kubernetes must be enabled."
  }
}

run "workload_identity_and_policy" {
  command = plan

  assert {
    condition     = azurerm_kubernetes_cluster.this.workload_identity_enabled && azurerm_kubernetes_cluster.this.oidc_issuer_enabled
    error_message = "Workload identity and OIDC issuer must be on."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.azure_policy_enabled
    error_message = "Azure Policy add-on must be on."
  }
}

run "network_policy_enforced" {
  command = plan

  assert {
    condition     = azurerm_kubernetes_cluster.this.network_profile[0].network_policy == "cilium"
    error_message = "Network policy must be enforced."
  }
}

run "system_pool_isolated_and_zonal" {
  command = plan

  assert {
    condition     = azurerm_kubernetes_cluster.this.default_node_pool[0].only_critical_addons_enabled
    error_message = "System pool should only run critical add-ons."
  }

  assert {
    condition     = length(azurerm_kubernetes_cluster.this.default_node_pool[0].zones) == 3
    error_message = "System pool should span three zones."
  }
}

run "spot_pool_gets_taint" {
  command = plan

  variables {
    user_node_pools = {
      spot = {
        vm_size   = "Standard_D4s_v5"
        min_count = 0
        max_count = 5
        priority  = "Spot"
      }
    }
  }

  assert {
    condition     = contains(azurerm_kubernetes_cluster_node_pool.user["spot"].node_taints, "kubernetes.azure.com/scalesetpriority=spot:NoSchedule")
    error_message = "Spot pools must be tainted."
  }
}

run "monitoring_and_defender_when_workspace_set" {
  command = plan

  variables {
    log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.OperationalInsights/workspaces/law"
  }

  assert {
    condition     = length(azurerm_kubernetes_cluster.this.microsoft_defender) == 1 && length(azurerm_monitor_diagnostic_setting.cluster) == 1
    error_message = "Defender for Containers and audit diagnostics should be on."
  }
}

run "rejects_bad_pool_name" {
  command = plan

  variables {
    user_node_pools = {
      "Bad_Name" = { vm_size = "Standard_D2s_v5", min_count = 1, max_count = 2 }
    }
  }

  expect_failures = [var.user_node_pools]
}
