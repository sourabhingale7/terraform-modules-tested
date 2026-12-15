# Azure AKS

AKS cluster built the way platform teams run it in production: private API server, Entra ID-only authentication with Azure RBAC, workload identity, Azure CNI overlay with Cilium network policy, and Defender for Containers.

## Security defaults

- Private cluster by default; local admin accounts disabled
- Entra ID + Azure RBAC for Kubernetes authorisation
- Workload identity and OIDC issuer for keyless pod access to Azure
- Azure Policy add-on and Key Vault CSI driver with secret rotation
- Cilium network policy on Azure CNI overlay
- System pool isolated to critical add-ons across three zones; Spot user pools auto-tainted
- Automatic patch upgrades in a weekly maintenance window
- Optional Container Insights, Defender for Containers and audit logs to Log Analytics

## Usage

```hcl
module "aks" {
  source = "github.com/sourabhingale7/terraform-modules-tested//modules/azure-aks?ref=v1.0.0"

  name                       = "aks-prod-uks"
  resource_group_name        = "rg-aks"
  location                   = "uksouth"
  subnet_id                  = module.vnet.subnet_ids["aks"]
  admin_group_object_ids     = ["<entra-group-object-id>"]
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id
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
| [azurerm_kubernetes_cluster.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/kubernetes_cluster) | resource |
| [azurerm_kubernetes_cluster_node_pool.user](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/kubernetes_cluster_node_pool) | resource |
| [azurerm_monitor_diagnostic_setting.cluster](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_diagnostic_setting) | resource |
| [azurerm_role_assignment.subnet](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_user_assigned_identity.cluster](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/user_assigned_identity) | resource |
| [azurerm_client_config.current](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/client_config) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| location | Azure region, e.g. uksouth. | `string` | n/a | yes |
| name | Name of the AKS cluster. | `string` | n/a | yes |
| resource\_group\_name | Existing resource group for the cluster. | `string` | n/a | yes |
| subnet\_id | Subnet for nodes and pods (Azure CNI overlay). | `string` | n/a | yes |
| admin\_group\_object\_ids | Entra ID group object IDs granted cluster admin via Azure RBAC. | `list(string)` | `[]` | no |
| api\_server\_authorized\_ip\_ranges | Allowed CIDRs for a public API server. Ignored for private clusters. | `list(string)` | `[]` | no |
| kubernetes\_version | Kubernetes version. Null uses the AKS default. | `string` | `null` | no |
| log\_analytics\_workspace\_id | Log Analytics workspace for Container Insights and Defender for Containers. Null disables both. | `string` | `null` | no |
| private\_cluster\_enabled | Make the API server private. Keep true for production. | `bool` | `true` | no |
| sku\_tier | Free for dev, Standard for production (uptime SLA). | `string` | `"Standard"` | no |
| system\_node\_pool | System node pool settings. | <pre>object({<br/>    vm_size    = optional(string, "Standard_D4s_v5")<br/>    min_count  = optional(number, 2)<br/>    max_count  = optional(number, 4)<br/>    zones      = optional(list(string), ["1", "2", "3"])<br/>    os_disk_gb = optional(number, 64)<br/>  })</pre> | `{}` | no |
| tags | Tags applied to every resource. | `map(string)` | `{}` | no |
| user\_node\_pools | Additional user node pools keyed by name (max 12 lowercase alphanumerics). | <pre>map(object({<br/>    vm_size     = string<br/>    min_count   = number<br/>    max_count   = number<br/>    zones       = optional(list(string), ["1", "2", "3"])<br/>    priority    = optional(string, "Regular")<br/>    node_labels = optional(map(string), {})<br/>    node_taints = optional(list(string), [])<br/>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| cluster\_ca\_certificate | Base64 cluster CA certificate, for the kubernetes and helm providers. |
| cluster\_id | Resource ID of the AKS cluster. |
| cluster\_name | Name of the AKS cluster. |
| host | Kubernetes API server URL, for the kubernetes and helm providers. |
| key\_vault\_secrets\_provider\_identity | Client ID of the Key Vault CSI driver identity. |
| kubelet\_identity\_object\_id | Object ID of the kubelet identity (grant AcrPull to this). |
| node\_resource\_group | Auto-generated resource group holding the node resources. |
| oidc\_issuer\_url | OIDC issuer URL, used for workload identity federated credentials. |
<!-- END_TF_DOCS -->
