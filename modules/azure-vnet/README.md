# Azure Virtual Network

Virtual network with a map of subnets. Every subnet gets its own NSG that ends with an explicit deny-all inbound rule, so only the traffic you declare gets in.

## Security defaults

- Deny-all inbound at priority 4096 on every NSG, with Azure Load Balancer probes allowed
- Allow rules are declared per subnet and scoped to specific ports and sources
- `default_outbound_access_enabled = false` on every subnet (implicit outbound is being retired)
- Opt out of NSGs for special subnets such as `AzureFirewallSubnet` or `GatewaySubnet`
- Optional NSG and VNet diagnostic logs to Log Analytics

## Usage

```hcl
module "vnet" {
  source = "github.com/sourabhingale7/terraform-modules-tested//modules/azure-vnet?ref=v1.0.0"

  name                = "vnet-prod-uks"
  resource_group_name = "rg-network"
  location            = "uksouth"

  subnets = {
    aks = { address_prefix = "10.10.0.0/20" }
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
  }
}
```

A runnable example is in [`examples/basic`](examples/basic).

## Tests

```bash
terraform init -backend=false
terraform test   # plan-level tests with mocked providers, no cloud account needed
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.7.0 |
| azurerm | >= 4.0, < 5.0 |

## Providers

| Name | Version |
|------|---------|
| azurerm | >= 4.0, < 5.0 |

## Resources

| Name | Type |
|------|------|
| [azurerm_monitor_diagnostic_setting.nsg](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_diagnostic_setting) | resource |
| [azurerm_monitor_diagnostic_setting.vnet](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_diagnostic_setting) | resource |
| [azurerm_network_security_group.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_group) | resource |
| [azurerm_network_security_rule.allow_inbound](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_rule) | resource |
| [azurerm_network_security_rule.allow_lb_probe](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_rule) | resource |
| [azurerm_network_security_rule.deny_all_inbound](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_rule) | resource |
| [azurerm_subnet.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet) | resource |
| [azurerm_subnet_network_security_group_association.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet_network_security_group_association) | resource |
| [azurerm_virtual_network.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_network) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| location | Azure region, e.g. uksouth. | `string` | n/a | yes |
| name | Name of the virtual network; also used as a prefix for NSGs. | `string` | n/a | yes |
| resource\_group\_name | Existing resource group to deploy into. | `string` | n/a | yes |
| subnets | Subnets to create, keyed by name. Each subnet gets its own NSG with a<br/>final deny-all inbound rule unless create\_nsg = false (required for<br/>special subnets such as AzureFirewallSubnet or GatewaySubnet). | <pre>map(object({<br/>    address_prefix                    = string<br/>    service_endpoints                 = optional(list(string), [])<br/>    private_endpoint_network_policies = optional(string, "Enabled")<br/>    create_nsg                        = optional(bool, true)<br/>    allowed_inbound = optional(list(object({<br/>      name                    = string<br/>      priority                = number<br/>      protocol                = string<br/>      source_address_prefix   = string<br/>      destination_port_ranges = list(string)<br/>    })), [])<br/>    delegation = optional(object({<br/>      name    = string<br/>      service = string<br/>      actions = list(string)<br/>    }))<br/>  }))</pre> | n/a | yes |
| address\_space | Address space for the virtual network. | `list(string)` | <pre>[<br/>  "10.10.0.0/16"<br/>]</pre> | no |
| dns\_servers | Custom DNS servers. Empty uses Azure-provided DNS. | `list(string)` | `[]` | no |
| log\_analytics\_workspace\_id | If set, NSG and VNet diagnostic logs are sent to this Log Analytics workspace. | `string` | `null` | no |
| tags | Tags applied to every resource. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| nsg\_ids | Map of subnet name to NSG ID (subnets with create\_nsg = false are omitted). |
| subnet\_ids | Map of subnet name to subnet ID. |
| vnet\_id | ID of the virtual network. |
| vnet\_name | Name of the virtual network. |
<!-- END_TF_DOCS -->
