resource "google_artifact_registry_repository" "main" {
  project         = var.project_id
  repository_id   = var.repository_id
  location        = lower(trimspace(var.location))
  format          = var.format
  mode            = "STANDARD_REPOSITORY"
  description     = var.description
  labels          = var.labels
  deletion_policy = var.deletion_policy

  dynamic "docker_config" {
    for_each = var.format == "DOCKER" ? [1] : []

    content {
      immutable_tags = coalesce(var.immutable_tags, true)
    }
  }
}

resource "google_artifact_registry_repository_iam_member" "reader" {
  for_each = var.readers

  project    = google_artifact_registry_repository.main.project
  location   = google_artifact_registry_repository.main.location
  repository = google_artifact_registry_repository.main.name
  role       = "roles/artifactregistry.reader"
  member     = each.value
}

resource "google_artifact_registry_repository_iam_member" "writer" {
  for_each = var.writers

  project    = google_artifact_registry_repository.main.project
  location   = google_artifact_registry_repository.main.location
  repository = google_artifact_registry_repository.main.name
  role       = "roles/artifactregistry.writer"
  member     = each.value
}
