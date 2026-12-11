variable "deletion_policy" {
  description = "Action to take when Terraform removes the bucket."
  type        = string
  default     = "DELETE"
  nullable    = false

  validation {
    condition     = contains(["DELETE", "PREVENT"], var.deletion_policy)
    error_message = "deletion_policy must be DELETE or PREVENT."
  }
}

variable "labels" {
  description = "Labels to assign to the bucket."
  type        = map(string)
  default     = {}
  nullable    = false
}

variable "location" {
  description = "Cloud Storage location for the bucket."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.location) != ""
    error_message = "location must not be blank."
  }
}

variable "name" {
  description = "Globally unique bucket name."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9._-]{1,220}[a-z0-9]$", var.name))
    error_message = "Use 3–222 lowercase letters, digits, dots, underscores, or hyphens for name. Start and end with a letter or digit."
  }

  validation {
    condition = strcontains(var.name, ".") ? alltrue([
      for part in split(".", var.name) : can(regex("^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$", part))
    ]) : length(var.name) <= 63
    error_message = "Limit undotted names to 63 characters. Each part of a dotted name must be a valid DNS label of 1–63 characters."
  }

  validation {
    condition     = !startswith(var.name, "goog") && !can(regex("g[o0][o0]gle", var.name))
    error_message = "name must not start with goog or contain google or a close misspelling such as g00gle."
  }

  validation {
    condition     = !can(regex("^[0-9]{1,3}([.][0-9]{1,3}){3}$", var.name))
    error_message = "name must not resemble an IPv4 address."
  }
}

variable "project_id" {
  description = "ID of the project that owns the bucket."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Use 6–30 lowercase ASCII letters, digits, or hyphens for project_id. Start with a letter and end with a letter or digit."
  }
}

variable "storage_class" {
  description = "Default storage class for new objects."
  type        = string
  default     = "STANDARD"
  nullable    = false

  validation {
    condition     = contains(["STANDARD", "NEARLINE", "COLDLINE", "ARCHIVE"], var.storage_class)
    error_message = "storage_class must be STANDARD, NEARLINE, COLDLINE, or ARCHIVE."
  }
}

variable "versioning" {
  description = "Whether to retain previous object generations."
  type        = bool
  default     = true
  nullable    = false
}
