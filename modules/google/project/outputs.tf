output "enabled_services" {
  description = "API service names managed by this module."
  value       = toset([for api in google_project_service.main : api.service])
}

output "project_id" {
  description = "Project ID available after all requested APIs are enabled."
  value       = google_project.main.project_id
  depends_on  = [google_project_service.main]
}

output "project_number" {
  description = "Project number assigned by Google Cloud."
  value       = google_project.main.number
}
