output "id" {
  description = "Full resource ID of the Cloud Run service."
  value       = google_cloud_run_v2_service.main.id
}

output "location" {
  description = "Region of the Cloud Run service."
  value       = google_cloud_run_v2_service.main.location
}

output "name" {
  description = "Name of the Cloud Run service."
  value       = google_cloud_run_v2_service.main.name
}

output "service_account_email" {
  description = "Email address of the runtime service account."
  value       = google_service_account.main.email
}

output "uri" {
  description = "URI of the Cloud Run service."
  value       = google_cloud_run_v2_service.main.uri
}
