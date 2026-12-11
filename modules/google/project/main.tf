resource "google_project" "main" {
  name            = var.name
  project_id      = var.project_id
  org_id          = var.org_id
  folder_id       = var.folder_id
  billing_account = var.billing_account_id
  labels          = var.labels
  deletion_policy = var.deletion_policy
}

resource "google_project_service" "main" {
  for_each = var.services

  project = google_project.main.project_id
  service = each.key

  deletion_policy            = "DELETE"
  disable_on_destroy         = true
  disable_dependent_services = false
}
