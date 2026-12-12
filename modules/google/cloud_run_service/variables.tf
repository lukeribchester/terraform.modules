variable "allow_unauthenticated" {
  description = "Disable the Invoker IAM check for requests allowed by ingress."
  type        = bool
  default     = false
  nullable    = false
}

variable "deletion_policy" {
  description = "Action to take when Terraform removes the service or runtime account."
  type        = string
  default     = "PREVENT"
  nullable    = false

  validation {
    condition     = contains(["PREVENT", "DELETE"], var.deletion_policy)
    error_message = "deletion_policy must be PREVENT or DELETE."
  }
}

variable "description" {
  description = "Optional description of the Cloud Run service."
  type        = string
  default     = null
}

variable "developers" {
  description = "IAM members with developer access to the service, keyed by stable labels."
  type        = map(string)
  default     = {}
  nullable    = false

  validation {
    condition = alltrue([
      for label, member in var.developers :
      trimspace(label) != "" && can(regex(local.iam_member_pattern, member))
    ])
    error_message = "Each entry in developers needs a nonblank key and a full IAM member identifier. Public and wildcard grants are not allowed."
  }

  validation {
    condition = length(distinct([
      for member in var.developers :
      can(regex("^principal(Set)?:", member)) ? member : try(lower(member), null)
    ])) == length(var.developers)
    error_message = "List each IAM member only once in developers."
  }
}

variable "environment_variables" {
  description = "Non-secret environment values keyed by variable name."
  type        = map(string)
  default     = {}
  nullable    = false

  validation {
    condition     = alltrue([for value in var.environment_variables : value != null])
    error_message = "Environment variable values must not be null."
  }
}

variable "image" {
  description = "Full container image path pinned to a SHA-256 digest."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex(local.image_pattern, var.image))
    error_message = "Use a registry host and image path followed by @sha256: and 64 lowercase hexadecimal digits, without a URL scheme."
  }

  validation {
    condition = (
      (!can(regex("^[^/]+-docker[.]pkg[.]dev(:[0-9]+)?/", var.image)) || length(split("/", var.image)) >= 4) &&
      (!can(regex("^([a-z0-9-]+[.])?gcr[.]io(:[0-9]+)?/", var.image)) || length(split("/", var.image)) >= 3)
    )
    error_message = "Include an image name after the repository endpoint and before the digest."
  }
}

variable "ingress" {
  description = "Ingress policy controlling which requests can reach the service."
  type        = string
  default     = "INGRESS_TRAFFIC_INTERNAL_ONLY"
  nullable    = false

  validation {
    condition = contains([
      "INGRESS_TRAFFIC_INTERNAL_ONLY",
      "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER",
      "INGRESS_TRAFFIC_ALL",
    ], var.ingress)
    error_message = "ingress must be INGRESS_TRAFFIC_INTERNAL_ONLY, INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER, or INGRESS_TRAFFIC_ALL."
  }
}

variable "invokers" {
  description = "IAM members allowed to invoke the service, keyed by stable labels."
  type        = map(string)
  default     = {}
  nullable    = false

  validation {
    condition     = !var.allow_unauthenticated || length(var.invokers) == 0
    error_message = "Leave invokers empty when allow_unauthenticated disables the Invoker IAM check."
  }

  validation {
    condition = alltrue([
      for label, member in var.invokers :
      trimspace(label) != "" && can(regex(local.iam_member_pattern, member))
    ])
    error_message = "Each entry in invokers needs a nonblank key and a full IAM member identifier. Public and wildcard grants are not allowed."
  }

  validation {
    condition = length(distinct([
      for member in var.invokers :
      can(regex("^principal(Set)?:", member)) ? member : try(lower(member), null)
    ])) == length(var.invokers)
    error_message = "List each IAM member only once in invokers."
  }
}

variable "labels" {
  description = "Labels to assign to the Cloud Run service."
  type        = map(string)
  default     = {}
  nullable    = false
}

variable "location" {
  description = "Region for the Cloud Run service."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.location) != ""
    error_message = "location must not be blank."
  }
}

variable "max_instance_count" {
  description = "Maximum number of instances across the service."
  type        = number
  nullable    = false

  validation {
    condition     = var.max_instance_count > 0 && floor(var.max_instance_count) == var.max_instance_count
    error_message = "max_instance_count must be a positive integer."
  }
}

variable "max_instance_request_concurrency" {
  description = "Maximum concurrent requests per instance."
  type        = number
  default     = 80
  nullable    = false

  validation {
    condition = (
      var.max_instance_request_concurrency >= 1 && var.max_instance_request_concurrency <= 1000 &&
      floor(var.max_instance_request_concurrency) == var.max_instance_request_concurrency
    )
    error_message = "max_instance_request_concurrency must be an integer from 1 to 1000."
  }
}

variable "min_instance_count" {
  description = "Minimum number of instances across the service."
  type        = number
  default     = 0
  nullable    = false

  validation {
    condition = (
      var.min_instance_count >= 0 && var.min_instance_count <= var.max_instance_count &&
      floor(var.min_instance_count) == var.min_instance_count
    )
    error_message = "min_instance_count must be an integer from zero to max_instance_count."
  }
}

variable "name" {
  description = "Name of the Cloud Run service."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]([a-z0-9-]{0,47}[a-z0-9])?$", var.name))
    error_message = "Use 1–49 lowercase letters, digits, or hyphens for name. Start with a letter and end with a letter or digit."
  }
}

variable "project_id" {
  description = "ID of the project that owns the service and runtime account."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Use 6–30 lowercase ASCII letters, digits, or hyphens for project_id. Start with a letter and end with a letter or digit."
  }
}

variable "secrets" {
  description = "Same-project secrets and their environment variable versions, keyed by stable labels."
  type = map(object({
    secret_id             = string
    environment_variables = map(number)
  }))
  default  = {}
  nullable = false

  validation {
    condition = alltrue([
      for label, secret in var.secrets :
      trimspace(label) != "" && can(regex("^[A-Za-z0-9_-]{1,255}$", secret.secret_id))
    ])
    error_message = "Each secret needs a nonblank key and a short secret_id of 1–255 letters, digits, hyphens, or underscores."
  }

  validation {
    condition     = length(distinct([for secret in var.secrets : try(secret.secret_id, null)])) == length(var.secrets)
    error_message = "List each secret_id once and group its environment variables in the same entry."
  }

  validation {
    condition = alltrue([
      for secret in var.secrets : try(
        length(secret.environment_variables) > 0 && alltrue([
          for version in secret.environment_variables : version > 0 && floor(version) == version
        ]), false
      )
    ])
    error_message = "Each secret needs at least one environment variable with a positive integer version."
  }
}

variable "service_account_id" {
  description = "Short account ID for the dedicated runtime service account."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.service_account_id))
    error_message = "Use 6–30 lowercase letters, digits, or hyphens for service_account_id. Start with a letter and end with a letter or digit."
  }
}

variable "service_account_users" {
  description = "IAM members allowed to act as the runtime account, keyed by stable labels."
  type        = map(string)
  default     = {}
  nullable    = false

  validation {
    condition = alltrue([
      for label, member in var.service_account_users :
      trimspace(label) != "" && can(regex(local.iam_member_pattern, member))
    ])
    error_message = "Each entry in service_account_users needs a nonblank key and a full IAM member identifier. Public and wildcard grants are not allowed."
  }

  validation {
    condition = length(distinct([
      for member in var.service_account_users :
      can(regex("^principal(Set)?:", member)) ? member : try(lower(member), null)
    ])) == length(var.service_account_users)
    error_message = "List each IAM member only once in service_account_users."
  }
}
