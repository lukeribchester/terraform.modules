variable "billing_account_id" {
  description = "ID of the existing billing account to link to the project."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.billing_account_id) != ""
    error_message = "billing_account_id must not be blank."
  }
}

variable "deletion_policy" {
  description = "Action to take when Terraform removes the project."
  type        = string
  default     = "PREVENT"
  nullable    = false

  validation {
    condition     = contains(["PREVENT", "ABANDON", "DELETE"], var.deletion_policy)
    error_message = "deletion_policy must be PREVENT, ABANDON, or DELETE."
  }
}

variable "folder_id" {
  description = "Numeric ID of the parent folder."
  type        = string
  default     = null

  validation {
    condition     = var.folder_id == null || can(regex("^[0-9]+$", var.folder_id))
    error_message = "folder_id must contain only digits when provided."
  }
}

variable "labels" {
  description = "Labels to assign to the project."
  type        = map(string)
  default     = {}
  nullable    = false
}

variable "name" {
  description = "Display name of the project."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.name) != ""
    error_message = "name must not be blank."
  }
}

variable "org_id" {
  description = "Numeric ID of the parent organization."
  type        = string
  default     = null

  validation {
    condition     = (var.org_id != null) != (var.folder_id != null)
    error_message = "Set exactly one of org_id or folder_id."
  }

  validation {
    condition     = var.org_id == null || can(regex("^[0-9]+$", var.org_id))
    error_message = "org_id must contain only digits when provided."
  }
}

variable "project_id" {
  description = "Permanent, globally unique project ID. Changing it requires replacement."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Use 6–30 lowercase ASCII letters, digits, or hyphens for project_id. Start with a letter and end with a letter or digit."
  }
}

variable "services" {
  description = "API service names to enable in the project."
  type        = set(string)
  default     = []
  nullable    = false

  validation {
    condition = alltrue([
      for service in var.services : service == null ? false : trimspace(service) != ""
    ])
    error_message = "Each entry in services must be a nonblank API service name."
  }
}
