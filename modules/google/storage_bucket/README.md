# Storage Bucket

## Purpose

Creates a private Google Cloud Storage bucket with uniform bucket-level access
and public access prevention.

## Usage

Use Terraform 1.9.0 or later and configure `hashicorp/google` 8.12.0 or later in
the caller. When using the [Project](../project) module, include
`storage.googleapis.com` in its `services` and pass `module.project.project_id`
as `project_id`.

From the repository root, replace the example project ID and bucket name with
your own.

```hcl
module "storage_bucket" {
  source = "./modules/google/storage_bucket"

  project_id      = "example-infra-42"
  name            = "example-state-8a7c13"
  location        = "europe-west4"
  storage_class   = "STANDARD"
  versioning      = true
  deletion_policy = "PREVENT"
}
```

Versioning keeps previous object generations. Noncurrent versions incur storage
costs until you explicitly remove them. There is no automatic cleanup. Soft
delete keeps deleted objects recoverable for seven days, even with versioning
disabled.

## Inputs

Changing the bucket name, project, or location requires replacement. The module
never empties the bucket automatically.

| Name | Type | Default | Description |
| ---- | ---- | ------- | ----------- |
| `deletion_policy` | `string` | `"DELETE"` | `DELETE` requests removal of an empty bucket. `PREVENT` blocks deletion and replacement. |
| `labels` | `map(string)` | `{}` | Bucket labels. |
| `location` | `string` | Required | Cloud Storage location, normalized to uppercase. |
| `name` | `string` | Required | Globally unique bucket name. Dotted names require domain verification. |
| `project_id` | `string` | Required | ID of the project that owns the bucket. |
| `storage_class` | `string` | `"STANDARD"` | Default storage class for new objects. Choose `STANDARD`, `NEARLINE`, `COLDLINE`, or `ARCHIVE`. |
| `versioning` | `bool` | `true` | Whether to retain previous object generations. |

## Outputs

| Name | Type | Description |
| ---- | ---- | ----------- |
| `name` | `string` | Bucket name. |
| `url` | `string` | Bucket URL in `gs://<bucket-name>` format. |
