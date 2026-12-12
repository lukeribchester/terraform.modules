locals {
  dns_label      = "[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?"
  domain_pattern = "${local.dns_label}([.]${local.dns_label})+"
  image_segment  = "[a-z0-9]+(([._]|__|-+)[a-z0-9]+)*"
  image_pattern  = "^${local.domain_pattern}(:[0-9]+)?(/${local.image_segment})+@sha256:[0-9a-f]{64}$"

  # Match named IAM members, including scoped workforce and workload identities.
  pool_path = "iam[.]googleapis[.]com/(projects/[0-9]+/locations/global/workloadIdentityPools|locations/global/workforcePools)/[a-z0-9.-]+"
  selector  = "[^\\p{Z}\\p{Cc}*/][^\\p{Z}\\p{Cc}*]*"
  iam_member_pattern = format("^(%s)$", join("|", [
    "(user|group|serviceAccount):(?i:[a-z0-9_+%-]+([.][a-z0-9_+%-]+)*@${local.domain_pattern})",
    "domain:(?i:${local.domain_pattern})",
    "project(Owner|Editor|Viewer):[a-z][a-z0-9-]{4,28}[a-z0-9]",
    "serviceAccount:[a-z0-9-]+[.]svc[.]id[.]goog\\[[a-z0-9-]+/[a-z0-9.-]+\\]",
    "principal://${local.pool_path}/(subject|kubernetes[.]serviceaccount[.]uid)/${local.selector}",
    "principalSet://${local.pool_path}/(group|attribute[.][a-z0-9_]+|namespace|kubernetes[.]cluster)/${local.selector}",
    "principalSet://cloudresourcemanager[.]googleapis[.]com/(projects|folders|organizations)/[0-9]+/type/ServiceAccount",
  ]))

  reserved_environment_names = [
    "PORT",
    "K_SERVICE",
    "K_REVISION",
    "K_CONFIGURATION",
    "GOOGLE_APPLICATION_CREDENTIALS",
  ]

  secret_environments = [
    for secret in var.secrets : {
      for name, version in secret.environment_variables : name => {
        secret_id = secret.secret_id
        version   = version
      }
    }
  ]

  # Keep the original names for duplicate detection before merging the lookups.
  environment_names = concat(keys(var.environment_variables), flatten([
    for entries in local.secret_environments : keys(entries)
  ]))
  secret_references = merge({}, local.secret_environments...)
}
