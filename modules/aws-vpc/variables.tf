variable "name" {
  description = "Name prefix applied to every resource."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]{3,32}$", var.name))
    error_message = "name must be 3-32 characters of lowercase letters, digits and hyphens."
  }
}

variable "cidr_block" {
  description = "IPv4 CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.cidr_block, 0))
    error_message = "cidr_block must be a valid IPv4 CIDR."
  }
}

variable "azs" {
  description = "Availability zones to spread subnets across (2 or 3 recommended)."
  type        = list(string)

  validation {
    condition     = length(var.azs) >= 2 && length(var.azs) <= 6
    error_message = "Provide between 2 and 6 availability zones."
  }
}

variable "public_subnet_newbits" {
  description = "Bits added to the VPC prefix for public subnets (e.g. /16 + 8 = /24)."
  type        = number
  default     = 8
}

variable "private_subnet_newbits" {
  description = "Bits added to the VPC prefix for private subnets (e.g. /16 + 4 = /20)."
  type        = number
  default     = 4
}

variable "nat_gateway_mode" {
  description = "NAT gateway layout: none, single (cheapest) or per_az (highly available)."
  type        = string
  default     = "single"

  validation {
    condition     = contains(["none", "single", "per_az"], var.nat_gateway_mode)
    error_message = "nat_gateway_mode must be one of: none, single, per_az."
  }
}

variable "enable_flow_logs" {
  description = "Send VPC flow logs to an encrypted CloudWatch log group."
  type        = bool
  default     = true
}

variable "flow_log_retention_days" {
  description = "Retention for the flow log group (365+ recommended for investigations)."
  type        = number
  default     = 365
}

variable "kubernetes_cluster_name" {
  description = "If set, subnets are tagged for EKS load balancer discovery."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
