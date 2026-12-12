resource "google_iam_workload_identity_pool" "main" {
  project                   = var.project_id
  workload_identity_pool_id = var.pool_id
  mode                      = "FEDERATION_ONLY"
  deletion_policy           = "DELETE"
}

resource "google_iam_workload_identity_pool_provider" "main" {
  project                            = var.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.main.workload_identity_pool_id
  workload_identity_pool_provider_id = var.provider_id
  attribute_mapping                  = var.attribute_mapping
  attribute_condition                = var.attribute_condition
  disabled                           = var.provider_disabled
  deletion_policy                    = "DELETE"

  oidc {
    issuer_uri = var.issuer_uri
  }
}
