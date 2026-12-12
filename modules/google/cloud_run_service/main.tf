resource "google_service_account" "main" {
  project         = var.project_id
  account_id      = var.service_account_id
  deletion_policy = var.deletion_policy
}

resource "google_secret_manager_secret_iam_member" "accessor" {
  for_each = var.secrets

  project   = var.project_id
  secret_id = each.value.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = google_service_account.main.member
}

resource "google_cloud_run_v2_service" "main" {
  project              = var.project_id
  name                 = var.name
  location             = lower(trimspace(var.location))
  description          = var.description
  labels               = var.labels
  ingress              = var.ingress
  invoker_iam_disabled = var.allow_unauthenticated
  deletion_policy      = var.deletion_policy
  deletion_protection  = var.deletion_policy == "PREVENT"

  scaling {
    min_instance_count = var.min_instance_count
    max_instance_count = var.max_instance_count
  }

  template {
    service_account                  = google_service_account.main.email
    max_instance_request_concurrency = var.max_instance_request_concurrency

    containers {
      image = var.image

      dynamic "env" {
        for_each = sort(distinct(local.environment_names))

        content {
          name  = env.value
          value = lookup(var.environment_variables, env.value, null)

          dynamic "value_source" {
            for_each = lookup(local.secret_references, env.value, null)[*]

            content {
              secret_key_ref {
                secret  = value_source.value.secret_id
                version = tostring(value_source.value.version)
              }
            }
          }
        }
      }
    }
  }

  traffic {
    type    = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
    percent = 100
  }

  lifecycle {
    precondition {
      condition     = length(local.environment_names) <= 1000
      error_message = "Use at most 1000 environment variables across environment_variables and secrets."
    }

    precondition {
      condition     = length(distinct(local.environment_names)) == length(local.environment_names)
      error_message = "Each environment variable name must be unique across plain settings and all secrets."
    }

    precondition {
      condition = alltrue([
        for name in local.environment_names :
        can(regex("^[A-Za-z_][A-Za-z0-9_]*$", name)) &&
        !contains(local.reserved_environment_names, name) && !startswith(name, "X_GOOGLE_")
      ])
      error_message = "Use letters, digits and underscores for environment names. Start with a letter or underscore and avoid reserved names and the X_GOOGLE_ prefix."
    }
  }

  depends_on = [google_secret_manager_secret_iam_member.accessor]
}

resource "google_cloud_run_v2_service_iam_member" "invoker" {
  for_each = var.invokers

  project  = google_cloud_run_v2_service.main.project
  location = google_cloud_run_v2_service.main.location
  name     = google_cloud_run_v2_service.main.name
  role     = "roles/run.servicesInvoker"
  member   = each.value
}

resource "google_cloud_run_v2_service_iam_member" "developer" {
  for_each = var.developers

  project  = google_cloud_run_v2_service.main.project
  location = google_cloud_run_v2_service.main.location
  name     = google_cloud_run_v2_service.main.name
  role     = "roles/run.developer"
  member   = each.value
}

resource "google_service_account_iam_member" "user" {
  for_each = var.service_account_users

  service_account_id = google_service_account.main.name
  role               = "roles/iam.serviceAccountUser"
  member             = each.value
}
