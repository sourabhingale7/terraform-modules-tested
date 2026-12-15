variable "name" {
  description = "Name of the virtual network; also used as a prefix for NSGs."
  type        = string
}

variable "resource_group_name" {
  description = "Existing resource group to deploy into."
  type        = string
}

variable "location" {
  description = "Azure region, e.g. uksouth."
  type        = string
}

variable "address_space" {
  description = "Address space for the virtual network."
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "subnets" {
  description = <<-EOT
    Subnets to create, keyed by name. Each subnet gets its own NSG with a
    final deny-all inbound rule unless create_nsg = false (required for
    special subnets such as AzureFirewallSubnet or GatewaySubnet).
  EOT
  type = map(object({
    address_prefix                    = string
    service_endpoints                 = optional(list(string), [])
    private_endpoint_network_policies = optional(string, "Enabled")
    create_nsg                        = optional(bool, true)
    allowed_inbound = optional(list(object({
      name                    = string
      priority                = number
      protocol                = string
      source_address_prefix   = string
      destination_port_ranges = list(string)
    })), [])
    delegation = optional(object({
      name    = string
      service = string
      actions = list(string)
    }))
  }))

  validation {
    condition     = alltrue([for s in values(var.subnets) : can(cidrhost(s.address_prefix, 0))])
    error_message = "Every subnet address_prefix must be a valid CIDR."
  }
}

variable "dns_servers" {
  description = "Custom DNS servers. Empty uses Azure-provided DNS."
  type        = list(string)
  default     = []
}

variable "log_analytics_workspace_id" {
  description = "If set, NSG and VNet diagnostic logs are sent to this Log Analytics workspace."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
