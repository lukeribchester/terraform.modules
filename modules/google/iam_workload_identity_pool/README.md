# Workload Identity Pool

## Purpose

Creates one workload identity pool and one OpenID Connect (OIDC) provider so
external workloads can authenticate to Google Cloud without service account keys.
The caller grants access to individual resources through IAM.

## Usage

Use Terraform 1.9.0 or later and configure `hashicorp/google` 8.12.0 or later in
the caller. The provider uses Google's default audience check against its
canonical resource name.

This example accepts GitHub Actions tokens only for pushes to `main` in one
repository owned by the specified organization. From the repository root,
replace the example project, owner, and repository IDs with your own.

```hcl
module "iam_workload_identity_pool" {
  source = "./modules/google/iam_workload_identity_pool"

  project_id  = "example-infra-42"
  pool_id     = "github-actions"
  provider_id = "github-oidc"
  issuer_uri  = "https://token.actions.githubusercontent.com"

  attribute_mapping = {
    "google.subject"                = "assertion.sub"
    "attribute.repository_id"       = "assertion.repository_id"
    "attribute.repository_owner_id" = "assertion.repository_owner_id"
    "attribute.event_name"          = "assertion.event_name"
    "attribute.ref"                 = "assertion.ref"
  }

  attribute_condition = <<-CEL
    assertion.repository_owner_id == '12345678' &&
    assertion.repository_id == '987654321' &&
    assertion.event_name == 'push' &&
    assertion.ref == 'refs/heads/main'
  CEL
}
```

For a repository-specific IAM grant, replace `<pool_name>` with the `pool_name`
output in `principalSet://iam.googleapis.com/<pool_name>/attribute.repository_id/987654321`.

## Inputs

Google reserves deleted pool and provider IDs for about 30 days.

| Name | Type | Default | Description |
| ---- | ---- | ------- | ----------- |
| `attribute_condition` | `string` | Required | Boolean CEL expression restricting accepted identities, up to 4,096 characters. |
| `attribute_mapping` | `map(string)` | Required | Map `google.subject`, optionally `google.groups` and up to 50 `attribute.<name>` keys. Each CEL expression can contain up to 2,048 characters. |
| `issuer_uri` | `string` | Required | Exact HTTPS issuer URL without credentials, query, or fragment. |
| `pool_id` | `string` | Required | Pool ID of 4–32 lowercase letters, digits, or hyphens without the reserved `gcp-` prefix. |
| `project_id` | `string` | Required | ID of the project that owns the pool. |
| `provider_disabled` | `bool` | `false` | Suspend new token exchanges. Issued tokens remain valid until expiry. |
| `provider_id` | `string` | Required | Provider ID with the same format as `pool_id`. |

## Outputs

| Name | Type | Description |
| ---- | ---- | ----------- |
| `pool_name` | `string` | Canonical pool resource name including the project number. |
| `provider_name` | `string` | Canonical provider resource name including the project number. |
