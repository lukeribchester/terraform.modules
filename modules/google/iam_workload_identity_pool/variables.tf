locals {
  issuer_uri_pattern = join("", [
    "(?i)^https://",
    "(?P<host>[a-z0-9.-]+|\\[[a-f0-9:.]+\\])",
    "(?::(?P<port>[0-9]{1,5}))?",
    "(?:/(?:[a-z0-9._~!$&'()*+,;=:@/-]|%[a-f0-9]{2})*)?$",
  ])
}

variable "attribute_condition" {
  description = "Boolean CEL expression restricting which external identities can authenticate."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.attribute_condition) != "" && length(var.attribute_condition) <= 4096
    error_message = "attribute_condition must be a nonblank CEL expression of at most 4,096 characters."
  }
}

variable "attribute_mapping" {
  description = "CEL expressions mapping OIDC claims to Google and custom attributes."
  type        = map(string)
  nullable    = false

  validation {
    condition     = contains(keys(var.attribute_mapping), "google.subject")
    error_message = "attribute_mapping must include google.subject."
  }

  validation {
    condition = alltrue([
      for key in keys(var.attribute_mapping) :
      contains(["google.subject", "google.groups"], key) || can(regex("^attribute[.][a-z0-9_]{1,100}$", key))
    ])
    error_message = "Use google.subject, google.groups, or attribute.<name> with 1–100 lowercase letters, digits, or underscores in the name."
  }

  validation {
    condition = length([
      for key in keys(var.attribute_mapping) : key if startswith(key, "attribute.")
    ]) <= 50
    error_message = "attribute_mapping supports at most 50 custom attributes."
  }

  validation {
    condition = alltrue([
      for expression in var.attribute_mapping :
      expression == null ? false : trimspace(expression) != "" && length(expression) <= 2048
    ])
    error_message = "Each attribute_mapping value must be a nonblank CEL expression of at most 2,048 characters."
  }
}

variable "issuer_uri" {
  description = "Exact HTTPS issuer URL from the OIDC issuer's metadata."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex(local.issuer_uri_pattern, var.issuer_uri))
    error_message = "issuer_uri must be an HTTPS URL with a host and no credentials, query, or fragment."
  }

  validation {
    condition = alltrue([
      for issuer in regexall(local.issuer_uri_pattern, var.issuer_uri) :
      (issuer.port == null ? true : tonumber(issuer.port) >= 1 && tonumber(issuer.port) <= 65535) &&
      (startswith(issuer.host, "[") ? can(cidrhost("${trim(issuer.host, "[]")}/128", 0)) : alltrue([
        for label in split(".", trimsuffix(issuer.host, ".")) :
        can(regex("(?i)^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$", label))
      ]))
    ])
    error_message = "issuer_uri must have a valid host and, if specified, a port between 1 and 65535."
  }
}

variable "pool_id" {
  description = "ID of the workload identity pool."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z0-9-]{4,32}$", var.pool_id)) && !startswith(var.pool_id, "gcp-")
    error_message = "Use 4–32 lowercase letters, digits, or hyphens for pool_id. The gcp- prefix is reserved."
  }
}

variable "project_id" {
  description = "ID of the project that owns the workload identity pool."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Use 6–30 lowercase ASCII letters, digits, or hyphens for project_id. Start with a letter and end with a letter or digit."
  }
}

variable "provider_disabled" {
  description = "Suspend new token exchanges without revoking tokens already issued."
  type        = bool
  default     = false
  nullable    = false
}

variable "provider_id" {
  description = "ID of the OIDC provider within the pool."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z0-9-]{4,32}$", var.provider_id)) && !startswith(var.provider_id, "gcp-")
    error_message = "Use 4–32 lowercase letters, digits, or hyphens for provider_id. The gcp- prefix is reserved."
  }
}
