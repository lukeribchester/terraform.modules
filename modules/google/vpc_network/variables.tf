variable "name" {
  description = "Name of the VPC network."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex(local.resource_name_pattern, var.name))
    error_message = "Use 1–63 lowercase letters, digits, or hyphens for name. Start with a letter and end with a letter or digit."
  }
}

variable "private_services_access" {
  description = "Name and IPv4 CIDR of the range to reserve for Private Services Access."
  type = object({
    name          = string
    ip_cidr_range = string
  })
  default = null

  validation {
    condition     = var.private_services_access == null ? true : can(regex(local.resource_name_pattern, var.private_services_access.name))
    error_message = "Use 1–63 lowercase letters, digits, or hyphens for private_services_access.name. Start with a letter and end with a letter or digit."
  }
}

variable "project_id" {
  description = "ID of the project that owns the VPC network."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Use 6–30 lowercase ASCII letters, digits, or hyphens for project_id. Start with a letter and end with a letter or digit."
  }
}

variable "subnets" {
  description = "Regional subnets keyed by their exact resource names."
  type = map(object({
    region                   = string
    ip_cidr_range            = string
    private_ip_google_access = optional(bool, true)
  }))
  default  = {}
  nullable = false

  validation {
    condition = alltrue([
      for name in keys(var.subnets) : can(regex(local.resource_name_pattern, name))
    ])
    error_message = "Use 1–63 lowercase letters, digits, or hyphens for each subnet key. Start with a letter and end with a letter or digit."
  }

  validation {
    condition = alltrue([
      for subnet in var.subnets : try(trimspace(subnet.region) != "", false)
    ])
    error_message = "Each subnet must specify a nonblank region."
  }
}
