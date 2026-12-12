# Artifact Registry Repository

## Purpose

Creates one standard Google Cloud Artifact Registry repository for container
images or packages and grants repository-level access to named identities.

## Usage

Use Terraform 1.9.0 or later and configure `hashicorp/google` 8.12.0 or later in
the caller. Include `artifactregistry.googleapis.com` in the
[Project](../project) module's `services`.

This example runs from the repository root alongside the
[Workload Identity Pool example](../iam_workload_identity_pool). Its existing
`module.iam_workload_identity_pool` maps `assertion.repository_id` to
`attribute.repository_id`. Replace the example IDs and reader email with your own.

```hcl
module "artifact_registry_repository" {
  source = "./modules/google/artifact_registry_repository"

  project_id     = "example-infra-42"
  repository_id  = "containers"
  location       = "europe-west4"
  format         = "DOCKER"
  immutable_tags = true

  readers = {
    runtime = "serviceAccount:image-reader@example-infra-42.iam.gserviceaccount.com"
  }

  writers = {
    github = "principalSet://iam.googleapis.com/${module.iam_workload_identity_pool.pool_name}/attribute.repository_id/987654321"
  }
}
```

Immutable tags cannot move to another digest. Use a unique tag for each release.
For Cloud Run, append the image name and digest to the repository endpoint,
for example `<registry_uri>/web@sha256:<digest>`.

## Inputs

Use stable labels as access map keys. Member identifiers can be computed.
The module rejects `allUsers`, `allAuthenticatedUsers`, and wildcard grants.
List each identity once across both maps. Writers can also read. Removing an
entry revokes only that managed grant and preserves unrelated members.

| Name | Type | Default | Description |
| ---- | ---- | ------- | ----------- |
| `deletion_policy` | `string` | `"DELETE"` | `DELETE` permits deletion of the repository and its artifacts. `PREVENT` blocks deletion and replacement. |
| `description` | `string` | `null` | Repository description. |
| `format` | `string` | `"DOCKER"` | `DOCKER`, `MAVEN`, `NPM`, `PYTHON`, `APT`, `YUM`, `KFP`, `GO`, or `GENERIC`. |
| `immutable_tags` | `bool` | `null` | Docker defaults to `true`. Set `false` to allow mutable tags. Leave null for other formats. |
| `labels` | `map(string)` | `{}` | Repository labels. |
| `location` | `string` | Required | Region or multi-region, normalized to lowercase. |
| `project_id` | `string` | Required | ID of the project that owns the repository. |
| `readers` | `map(string)` | `{}` | IAM members granted `roles/artifactregistry.reader`. |
| `repository_id` | `string` | Required | Short repository name. |
| `writers` | `map(string)` | `{}` | IAM members granted `roles/artifactregistry.writer`. |

## Outputs

| Name | Type | Description |
| ---- | ---- | ----------- |
| `id` | `string` | Full repository resource ID. |
| `readers` | `map(string)` | Managed reader identifiers keyed by input label. |
| `registry_uri` | `string` | Repository endpoint reported by Artifact Registry. |
| `writers` | `map(string)` | Managed writer identifiers keyed by input label. |
