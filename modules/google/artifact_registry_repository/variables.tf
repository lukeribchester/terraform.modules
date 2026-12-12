locals {
  # Require a typed member to exclude public principals and reject wildcard grants.
  iam_member_pattern = "^[a-zA-Z]+:[^\\p{Z}\\p{Cc}*]+$"
}

variable "deletion_policy" {
  description = "Action to take when Terraform removes the repository."
  type        = string
  default     = "DELETE"
  nullable    = false

  validation {
    condition     = contains(["DELETE", "PREVENT"], var.deletion_policy)
    error_message = "deletion_policy must be DELETE or PREVENT."
  }
}

variable "description" {
  description = "Optional description of the repository."
  type        = string
  default     = null
}

variable "format" {
  description = "Artifact format stored in the repository."
  type        = string
  default     = "DOCKER"
  nullable    = false

  validation {
    condition     = contains(["DOCKER", "MAVEN", "NPM", "PYTHON", "APT", "YUM", "KFP", "GO", "GENERIC"], var.format)
    error_message = "format must be DOCKER, MAVEN, NPM, PYTHON, APT, YUM, KFP, GO, or GENERIC."
  }
}

variable "immutable_tags" {
  description = "Prevent Docker tags from moving to another digest. Defaults to true for Docker."
  type        = bool
  default     = null

  validation {
    condition     = var.immutable_tags == null || var.format == "DOCKER"
    error_message = "Set immutable_tags only for DOCKER repositories. Omit it or use null for other formats."
  }
}

variable "labels" {
  description = "Labels to assign to the repository."
  type        = map(string)
  default     = {}
  nullable    = false
}

variable "location" {
  description = "Region or multi-region for the repository."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.location) != ""
    error_message = "location must not be blank."
  }
}

variable "project_id" {
  description = "ID of the project that owns the repository."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Use 6–30 lowercase ASCII letters, digits, or hyphens for project_id. Start with a letter and end with a letter or digit."
  }
}

variable "readers" {
  description = "IAM members with read access, keyed by stable caller-chosen labels."
  type        = map(string)
  default     = {}
  nullable    = false

  validation {
    condition = alltrue([
      for label, member in var.readers :
      trimspace(label) != "" && can(regex(local.iam_member_pattern, member))
    ])
    error_message = "Each reader needs a nonblank key and a full IAM member identifier. Public and wildcard grants are not allowed."
  }
}

variable "repository_id" {
  description = "Short repository name within the project and location."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[^/\\p{Z}\\p{Cc}]+$", var.repository_id))
    error_message = "repository_id must be a nonblank short name without whitespace or a resource path."
  }
}

variable "writers" {
  description = "IAM members with read and publish access, keyed by stable caller-chosen labels."
  type        = map(string)
  default     = {}
  nullable    = false

  validation {
    condition = alltrue([
      for label, member in var.writers :
      trimspace(label) != "" && can(regex(local.iam_member_pattern, member))
    ])
    error_message = "Each writer needs a nonblank key and a full IAM member identifier. Public and wildcard grants are not allowed."
  }

  # Compare both maps here only. Federated principal identifiers are case-sensitive.
  validation {
    condition = length(distinct([
      for member in concat(values(var.readers), values(var.writers)) :
      can(regex("^principal(Set|Hierarchy)?:", member)) ? member : try(lower(member), null)
    ])) == length(var.readers) + length(var.writers)
    error_message = "List each IAM member once across readers and writers. Writers already have read access."
  }
}
