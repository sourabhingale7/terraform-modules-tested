variable "name" {
  description = "Storage account name (3-24 lowercase letters and digits, globally unique)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "name must be 3-24 lowercase letters and digits."
  }
}

variable "resource_group_name" {
  description = "Existing resource group."
  type        = string
}

variable "location" {
  description = "Azure region, e.g. uksouth."
  type        = string
}

variable "replication_type" {
  description = "LRS, ZRS, GRS, RAGRS, GZRS or RAGZRS."
  type        = string
  default     = "ZRS"
}

variable "containers" {
  description = "Private blob containers to create."
  type        = list(string)
  default     = []
}

variable "allowed_ip_ranges" {
  description = "Public IPs/CIDRs allowed through the storage firewall."
  type        = list(string)
  default     = []
}

variable "allowed_subnet_ids" {
  description = "Subnets (with the Microsoft.Storage service endpoint) allowed through the firewall."
  type        = list(string)
  default     = []
}

variable "private_endpoint_subnet_id" {
  description = "If set, a blob private endpoint is created in this subnet."
  type        = string
  default     = null
}

variable "private_dns_zone_id" {
  description = "privatelink.blob.core.windows.net zone ID for the private endpoint."
  type        = string
  default     = null
}

variable "soft_delete_days" {
  description = "Soft delete retention for blobs and containers."
  type        = number
  default     = 14
}

variable "log_analytics_workspace_id" {
  description = "If set, blob read/write/delete logs go to this workspace."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
