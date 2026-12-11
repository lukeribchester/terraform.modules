variable "constraint_name" {
  description = "Short name of the boolean constraint, without the constraints/ prefix."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9_-]*([.][A-Za-z0-9_-]+)*$", var.constraint_name))
    error_message = "Use a short constraint_name such as compute.skipDefaultNetworkCreation, without whitespace or a path prefix."
  }
}

variable "enforce" {
  description = "Whether to enforce the constraint on the parent."
  type        = bool
  nullable    = false
}

variable "parent" {
  description = "Resource name of the organization, folder, or project where the policy applies."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^(organizations|folders|projects)/[0-9]+$", var.parent))
    error_message = "parent must be organizations/<id>, folders/<id>, or projects/<number> with a numeric identifier."
  }
}
