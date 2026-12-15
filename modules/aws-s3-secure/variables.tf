variable "bucket_name" {
  description = "Globally unique bucket name."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "bucket_name must be a valid S3 bucket name."
  }
}

variable "kms_key_arn" {
  description = "Existing KMS key ARN. Null creates a dedicated key with rotation."
  type        = string
  default     = null
}

variable "versioning_enabled" {
  description = "Keep object versions (recommended for anything you cannot recreate)."
  type        = bool
  default     = true
}

variable "noncurrent_version_expiration_days" {
  description = "Delete old object versions after this many days."
  type        = number
  default     = 90
}

variable "transition_to_ia_days" {
  description = "Move current objects to STANDARD_IA after this many days. Null disables."
  type        = number
  default     = 30
}

variable "access_log_bucket" {
  description = "Bucket that receives server access logs. Its policy must allow logging.s3.amazonaws.com to write. Null disables access logging."
  type        = string
  default     = null
}

variable "object_lock_days" {
  description = "Governance-mode object lock retention in days. Null disables (cannot be enabled later)."
  type        = number
  default     = null
}

variable "force_destroy" {
  description = "Allow terraform destroy to delete a non-empty bucket. Only for test environments."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
