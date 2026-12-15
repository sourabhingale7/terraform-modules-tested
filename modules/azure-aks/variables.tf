variable "name" {
  description = "Name of the AKS cluster."
  type        = string
}

variable "resource_group_name" {
  description = "Existing resource group for the cluster."
  type        = string
}

variable "location" {
  description = "Azure region, e.g. uksouth."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version. Null uses the AKS default."
  type        = string
  default     = null
}

variable "sku_tier" {
  description = "Free for dev, Standard for production (uptime SLA)."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Free", "Standard", "Premium"], var.sku_tier)
    error_message = "sku_tier must be Free, Standard or Premium."
  }
}

variable "subnet_id" {
  description = "Subnet for nodes and pods (Azure CNI overlay)."
  type        = string
}

variable "private_cluster_enabled" {
  description = "Make the API server private. Keep true for production."
  type        = bool
  default     = true
}

variable "api_server_authorized_ip_ranges" {
  description = "Allowed CIDRs for a public API server. Ignored for private clusters."
  type        = list(string)
  default     = []
}

variable "admin_group_object_ids" {
  description = "Entra ID group object IDs granted cluster admin via Azure RBAC."
  type        = list(string)
  default     = []
}

variable "system_node_pool" {
  description = "System node pool settings."
  type = object({
    vm_size    = optional(string, "Standard_D4s_v5")
    min_count  = optional(number, 2)
    max_count  = optional(number, 4)
    zones      = optional(list(string), ["1", "2", "3"])
    os_disk_gb = optional(number, 64)
  })
  default = {}
}

variable "user_node_pools" {
  description = "Additional user node pools keyed by name (max 12 lowercase alphanumerics)."
  type = map(object({
    vm_size     = string
    min_count   = number
    max_count   = number
    zones       = optional(list(string), ["1", "2", "3"])
    priority    = optional(string, "Regular")
    node_labels = optional(map(string), {})
    node_taints = optional(list(string), [])
  }))
  default = {}

  validation {
    condition     = alltrue([for k in keys(var.user_node_pools) : can(regex("^[a-z][a-z0-9]{0,11}$", k))])
    error_message = "Node pool names must be 1-12 lowercase alphanumerics starting with a letter."
  }
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace for Container Insights and Defender for Containers. Null disables both."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
