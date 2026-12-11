resource "google_storage_bucket" "main" {
  project         = var.project_id
  name            = var.name
  location        = upper(trimspace(var.location))
  storage_class   = var.storage_class
  labels          = var.labels
  deletion_policy = var.deletion_policy

  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false

  soft_delete_policy {
    retention_duration_seconds = 604800
  }

  versioning {
    enabled = var.versioning
  }
}
