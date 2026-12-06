variable "project" {
  description = "Short name of the product or company, used in names and the Project tag (lowercase, digits, hyphens)."
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}$", var.project))
    error_message = "Use 2-31 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "environment" {
  description = "Which environment this is: production, staging or development."
  type        = string
  validation {
    condition     = contains(["production", "staging", "development"], var.environment)
    error_message = "Use production, staging or development."
  }
}

variable "owner" {
  description = "Who answers for spend on what this kit manages: a team or a person's email. Goes in the Owner tag."
  type        = string
}

variable "cost_centre" {
  description = "Cost centre or budget line for the CostCentre tag, e.g. engineering."
  type        = string
  default     = "engineering"
}

variable "bucket_name" {
  description = "Name for the state bucket. null makes <project>-tfstate-<account ID>-<region>, which is unique."
  type        = string
  default     = null
  validation {
    condition     = var.bucket_name == null || can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "Use 3-63 lowercase letters, digits, dots and hyphens."
  }
}

variable "kms_key_arn" {
  description = "Your own KMS key for the state. null uses S3-managed keys (SSE-S3), which cost nothing."
  type        = string
  default     = null
}

variable "noncurrent_version_days" {
  description = "Delete an old state version this many days after it was replaced (the newest keep_versions are always kept)."
  type        = number
  default     = 90
  validation {
    condition     = var.noncurrent_version_days >= 1
    error_message = "Use 1 or more days."
  }
}

variable "keep_versions" {
  description = "How many old versions of each state file to keep whatever their age, for rollback."
  type        = number
  default     = 10
  validation {
    condition     = var.keep_versions >= 1 && var.keep_versions <= 100
    error_message = "Use 1 to 100."
  }
}

variable "force_destroy" {
  description = "Let terraform destroy delete the bucket with all state in it. Leave false: state is hard to rebuild."
  type        = bool
  default     = false
}

variable "extra_tags" {
  description = "More tags to add to everything this kit creates."
  type        = map(string)
  default     = {}
}
