output "pool_name" {
  description = "Canonical pool resource name, including the project number."
  value       = google_iam_workload_identity_pool.main.name
}

output "provider_name" {
  description = "Canonical OIDC provider resource name, including the project number."
  value       = google_iam_workload_identity_pool_provider.main.name
}
