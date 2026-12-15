output "cluster_id" {
  description = "Resource ID of the AKS cluster."
  value       = azurerm_kubernetes_cluster.this.id
}

output "cluster_name" {
  description = "Name of the AKS cluster."
  value       = azurerm_kubernetes_cluster.this.name
}

output "oidc_issuer_url" {
  description = "OIDC issuer URL, used for workload identity federated credentials."
  value       = azurerm_kubernetes_cluster.this.oidc_issuer_url
}

output "kubelet_identity_object_id" {
  description = "Object ID of the kubelet identity (grant AcrPull to this)."
  value       = try(azurerm_kubernetes_cluster.this.kubelet_identity[0].object_id, null)
}

output "key_vault_secrets_provider_identity" {
  description = "Client ID of the Key Vault CSI driver identity."
  value       = try(azurerm_kubernetes_cluster.this.key_vault_secrets_provider[0].secret_identity[0].client_id, null)
}

output "node_resource_group" {
  description = "Auto-generated resource group holding the node resources."
  value       = azurerm_kubernetes_cluster.this.node_resource_group
}

output "host" {
  description = "Kubernetes API server URL, for the kubernetes and helm providers."
  value       = try(azurerm_kubernetes_cluster.this.kube_config[0].host, null)
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "Base64 cluster CA certificate, for the kubernetes and helm providers."
  value       = try(azurerm_kubernetes_cluster.this.kube_config[0].cluster_ca_certificate, null)
  sensitive   = true
}
