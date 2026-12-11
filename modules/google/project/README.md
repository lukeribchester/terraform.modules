# Project

## Purpose

Creates a Google Cloud project under an organization or folder, links an existing
billing account, and enables the requested APIs.

## Usage

Use Terraform 1.9.0 or later and configure `hashicorp/google` 8.12.0 or later in
the caller. The caller needs permission to create projects under the chosen
parent, read and link the billing account, and enable and disable project APIs.
The Service Usage API (`serviceusage.googleapis.com`) must be enabled in the
project making the requests.

To prevent a default VPC, ensure `constraints/compute.skipDefaultNetworkCreation`
is enforced on the parent before creating the project.

From the repository root, replace the example IDs with your own.

```hcl
module "project" {
  source = "./modules/google/project"

  name               = "Example Analytics"
  project_id         = "example-analytics-42"
  org_id             = "123456789012"
  billing_account_id = "012345-6789AB-CDEF01"
  labels             = { environment = "dev" }
  services           = ["storage.googleapis.com"]
}
```

## Inputs

Set exactly one of `org_id` or `folder_id`.

| Name | Type | Default | Description |
| ---- | ---- | ------- | ----------- |
| `billing_account_id` | `string` | Required | Existing billing account ID. |
| `deletion_policy` | `string` | `"PREVENT"` | `PREVENT` blocks removal, `ABANDON` leaves the project in Google Cloud, and `DELETE` requests deletion. |
| `folder_id` | `string` | `null` | Numeric parent folder ID. |
| `labels` | `map(string)` | `{}` | Project labels. |
| `name` | `string` | Required | Project display name. |
| `org_id` | `string` | `null` | Numeric parent organization ID. |
| `project_id` | `string` | Required | Globally unique project ID. Changing it requires replacement. |
| `services` | `set(string)` | `[]` | API service names. Removing a name requests that Google Cloud disable that API. Removal fails if other enabled services depend on it. |

## Outputs

| Name | Type | Description |
| ---- | ---- | ----------- |
| `enabled_services` | `set(string)` | Only the API service names managed by this module. |
| `project_id` | `string` | Project ID for resources that must wait for API enablement. |
| `project_number` | `string` | Project number assigned by Google Cloud. |
