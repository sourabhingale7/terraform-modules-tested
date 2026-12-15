mock_provider "azurerm" {
  mock_resource "azurerm_subnet" {
    defaults = { id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/virtualNetworks/vnet/subnets/mock" }
  }
  mock_resource "azurerm_network_security_group" {
    defaults = { id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/networkSecurityGroups/mock" }
  }
  mock_resource "azurerm_virtual_network" {
    defaults = { id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/virtualNetworks/mock" }
  }
}

variables {
  name                = "vnet-test"
  resource_group_name = "rg-test"
  location            = "uksouth"
  subnets = {
    app = {
      address_prefix = "10.10.1.0/24"
      allowed_inbound = [{
        name                    = "AllowHttpsFromFrontDoor"
        priority                = 100
        protocol                = "Tcp"
        source_address_prefix   = "AzureFrontDoor.Backend"
        destination_port_ranges = ["443"]
      }]
    }
    data = {
      address_prefix    = "10.10.2.0/24"
      service_endpoints = ["Microsoft.Storage"]
    }
    AzureFirewallSubnet = {
      address_prefix = "10.10.255.0/26"
      create_nsg     = false
    }
  }
}

run "nsg_per_subnet_except_opted_out" {
  command = plan

  assert {
    condition     = length(azurerm_network_security_group.this) == 2
    error_message = "Expected NSGs only for app and data subnets."
  }

  assert {
    condition     = !contains(keys(azurerm_network_security_group.this), "AzureFirewallSubnet")
    error_message = "AzureFirewallSubnet must not get an NSG."
  }
}

run "every_nsg_ends_with_deny_all" {
  command = plan

  assert {
    condition     = alltrue([for r in azurerm_network_security_rule.deny_all_inbound : r.access == "Deny" && r.priority == 4096 && r.source_address_prefix == "*"])
    error_message = "Each NSG needs a deny-all inbound rule at priority 4096."
  }
}

run "explicit_allow_rules_only" {
  command = plan

  assert {
    condition     = length(azurerm_network_security_rule.allow_inbound) == 1
    error_message = "Only the declared allow rule should exist."
  }

  assert {
    condition     = azurerm_network_security_rule.allow_inbound["app/AllowHttpsFromFrontDoor"].destination_port_ranges == toset(["443"])
    error_message = "Allow rule should be scoped to 443."
  }
}

run "no_default_outbound_access" {
  command = plan

  assert {
    condition     = alltrue([for s in azurerm_subnet.this : s.default_outbound_access_enabled == false])
    error_message = "Subnets should not rely on implicit default outbound access."
  }
}

run "diagnostics_only_when_workspace_given" {
  command = plan

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.nsg) == 0
    error_message = "No diagnostics expected without a workspace."
  }
}

run "diagnostics_enabled" {
  command = plan

  variables {
    log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.OperationalInsights/workspaces/law"
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.nsg) == 2 && length(azurerm_monitor_diagnostic_setting.vnet) == 1
    error_message = "Diagnostics should be created for each NSG and the VNet."
  }
}

run "rejects_invalid_cidr" {
  command = plan

  variables {
    subnets = { bad = { address_prefix = "not-a-cidr" } }
  }

  expect_failures = [var.subnets]
}
