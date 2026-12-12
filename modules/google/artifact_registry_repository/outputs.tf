output "id" {
  description = "Full resource ID of the repository."
  value       = google_artifact_registry_repository.main.id
}

output "readers" {
  description = "Managed reader IAM members keyed by their input labels."
  value       = tomap({ for label, grant in google_artifact_registry_repository_iam_member.reader : label => grant.member })
}

output "registry_uri" {
  description = "Repository endpoint reported by Artifact Registry."
  value       = google_artifact_registry_repository.main.registry_uri
}

output "writers" {
  description = "Managed writer IAM members keyed by their input labels."
  value       = tomap({ for label, grant in google_artifact_registry_repository_iam_member.writer : label => grant.member })
}
