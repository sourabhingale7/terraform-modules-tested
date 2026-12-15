# Azure Storage (secure account)

Storage account aligned with the Microsoft Cloud Security Benchmark: Entra ID-only access, TLS 1.2, a default-deny firewall, double encryption and soft delete, with an optional private endpoint.

## Security defaults

- Shared keys and local (SFTP) users disabled, so access is Entra ID only
- HTTPS-only with TLS 1.2 minimum; anonymous blob access off
- Firewall defaults to Deny; public network access off when a private endpoint is used
- Infrastructure (double) encryption, versioning, change feed and soft delete
- Optional blob read/write/delete logs to Log Analytics

## Usage

```hcl
module "storage" {
  source = "github.com/sourabhingale7/terraform-modules-tested//modules/azure-storage-secure?ref=v1.0.0"

  name                       = "stprodsecure001"
  resource_group_name        = "rg-data"
  location                   = "uksouth"
  containers                 = ["raw", "curated"]
  private_endpoint_subnet_id = module.vnet.subnet_ids["private-endpoints"]
  private_dns_zone_id        = azurerm_private_dns_zone.blob.id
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
| [azurerm_monitor_diagnostic_setting.blob](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_diagnostic_setting) | resource |
| [azurerm_private_endpoint.blob](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_endpoint) | resource |
| [azurerm_storage_account.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_account) | resource |
| [azurerm_storage_container.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_container) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| location | Azure region, e.g. uksouth. | `string` | n/a | yes |
| name | Storage account name (3-24 lowercase letters and digits, globally unique). | `string` | n/a | yes |
| resource\_group\_name | Existing resource group. | `string` | n/a | yes |
| allowed\_ip\_ranges | Public IPs/CIDRs allowed through the storage firewall. | `list(string)` | `[]` | no |
| allowed\_subnet\_ids | Subnets (with the Microsoft.Storage service endpoint) allowed through the firewall. | `list(string)` | `[]` | no |
| containers | Private blob containers to create. | `list(string)` | `[]` | no |
| log\_analytics\_workspace\_id | If set, blob read/write/delete logs go to this workspace. | `string` | `null` | no |
| private\_dns\_zone\_id | privatelink.blob.core.windows.net zone ID for the private endpoint. | `string` | `null` | no |
| private\_endpoint\_subnet\_id | If set, a blob private endpoint is created in this subnet. | `string` | `null` | no |
| replication\_type | LRS, ZRS, GRS, RAGRS, GZRS or RAGZRS. | `string` | `"ZRS"` | no |
| soft\_delete\_days | Soft delete retention for blobs and containers. | `number` | `14` | no |
| tags | Tags applied to every resource. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| container\_ids | Map of container name to resource ID. |
| primary\_blob\_endpoint | Blob service endpoint. |
| principal\_id | Object ID of the account's system-assigned identity (for customer-managed keys). |
| storage\_account\_id | Resource ID of the storage account. |
| storage\_account\_name | Name of the storage account. |
<!-- END_TF_DOCS -->
