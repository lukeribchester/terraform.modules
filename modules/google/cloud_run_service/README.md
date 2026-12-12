# Cloud Run Service

## Purpose

Runs one container as a regional Cloud Run v2 service with a dedicated runtime
account, explicit access grants, and versioned Secret Manager references.

## Usage

Use Terraform 1.9.0 or later and configure `hashicorp/google` 8.12.0 or later in
the caller. The [Project](../project) module manages API enablement.

From the repository root, use this private service alongside the
[Artifact Registry Repository example](../artifact_registry_repository).
Replace the sample digest with one published by CI and supply your own IDs
and secret version.

```hcl
module "cloud_run_service" {
  source = "./modules/google/cloud_run_service"

  project_id         = "example-infra-42"
  name               = "web"
  location           = "europe-west4"
  service_account_id = "web-runtime"
  image              = "${module.artifact_registry_repository.registry_uri}/web@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
  max_instance_count = 10

  invokers = {
    worker = "serviceAccount:worker@example-infra-42.iam.gserviceaccount.com"
  }

  environment_variables = {
    LOG_LEVEL = "info"
  }

  secrets = {
    database = {
      secret_id             = "database-password"
      environment_variables = { DB_PASSWORD = 3 }
    }
  }
}
```

Terraform deploys a new revision when the digest changes. Restore an earlier
digest to roll back the image. The latest ready revision receives all traffic.

Ingress limits which requests reach the service. Direct public access requires
both `ingress = "INGRESS_TRAFFIC_ALL"` and `allow_unauthenticated = true`.
For production custom domains, use a separate external Application Load Balancer.

## Inputs

Use stable keys for access maps and secrets. IAM members may be computed.
List each identity once per role. Public and wildcard grants are rejected.
Removing an entry revokes only that grant.

Each secret ID identifies one existing secret in the same project. Map one or
more environment names to positive integer versions. The runtime account gets
one accessor grant per secret. Terraform never reads the secret values.

Use up to 1000 unique names across all environment variables. Names must match
`^[A-Za-z_][A-Za-z0-9_]*$`. Cloud Run reserves `PORT`, `K_SERVICE`, `K_REVISION`,
`K_CONFIGURATION`, and the `X_GOOGLE_` prefix. The module also reserves
`GOOGLE_APPLICATION_CREDENTIALS`.

| Name | Type | Default | Description |
| ---- | ---- | ------- | ----------- |
| `allow_unauthenticated` | `bool` | `false` | Disable the Invoker IAM check. Leave `invokers` empty when enabled. |
| `deletion_policy` | `string` | `"PREVENT"` | Protects the service and runtime account. Set and apply `DELETE` before removal or replacement. |
| `description` | `string` | `null` | Service description. |
| `developers` | `map(string)` | `{}` | Members granted `roles/run.developer` on the service. |
| `environment_variables` | `map(string)` | `{}` | Non-secret values keyed by environment name. |
| `image` | `string` | Required | Full image path pinned by `@sha256:` and 64 lowercase hexadecimal digits. |
| `ingress` | `string` | `"INGRESS_TRAFFIC_INTERNAL_ONLY"` | Also accepts `INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER` or `INGRESS_TRAFFIC_ALL`. |
| `invokers` | `map(string)` | `{}` | Members granted `roles/run.servicesInvoker` on the service. |
| `labels` | `map(string)` | `{}` | Service labels. |
| `location` | `string` | Required | Service region, normalized to lowercase. |
| `max_instance_count` | `number` | Required | Positive integer limit for the service. |
| `max_instance_request_concurrency` | `number` | `80` | Concurrent requests per instance, from 1 to 1000. |
| `min_instance_count` | `number` | `0` | Minimum instances, from zero to `max_instance_count`. |
| `name` | `string` | Required | Service name, 1–49 characters. |
| `project_id` | `string` | Required | ID of the project that owns the service. |
| `secrets` | `map(object({ secret_id = string, environment_variables = map(number) }))` | `{}` | Short secret IDs and pinned versions by environment name. |
| `service_account_id` | `string` | Required | Runtime account ID, 6–30 characters. |
| `service_account_users` | `map(string)` | `{}` | Members granted `roles/iam.serviceAccountUser` on the runtime account. |

## Outputs

| Name | Type | Description |
| ---- | ---- | ----------- |
| `id` | `string` | Full service resource ID. |
| `location` | `string` | Service region. |
| `name` | `string` | Service name. |
| `service_account_email` | `string` | Runtime account email address. |
| `uri` | `string` | Service URI. |
