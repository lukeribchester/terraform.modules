# Organization Policy

## Purpose

Manages one unconditional boolean policy on a Google Cloud organization, folder,
or project.

## Usage

Use Terraform 1.9.0 or later and configure `hashicorp/google` 8.12.0 or later in
the caller. The caller needs Organization Policy Administrator
(`roles/orgpolicy.policyAdmin`) or equivalent permissions. Use an existing
administration project for quota and ensure the Organization Policy API
(`orgpolicy.googleapis.com`) is enabled there.

From the repository root, replace the example organization ID with your own.

```hcl
module "org_policy" {
  source = "./modules/google/org_policy"

  parent          = "organizations/123456789012"
  constraint_name = "compute.skipDefaultNetworkCreation"
  enforce         = true
}
```

For this example, check that the policy is effective on the intended parent
before creating a project. Propagation can take up to 15 minutes. Verify that
the new project has no default VPC. Existing networks are unaffected.

## Inputs

Setting `enforce = false` keeps an explicit policy that can override inherited
enforcement. Removing the module deletes the local policy and restores the
inherited policy or Google's default.

| Name | Type | Default | Description |
| ---- | ---- | ------- | ----------- |
| `constraint_name` | `string` | Required | Short, case-sensitive constraint name without the `constraints/` prefix. |
| `enforce` | `bool` | Required | Whether to enforce the constraint. |
| `parent` | `string` | Required | `organizations/<id>`, `folders/<id>`, or `projects/<number>` with a numeric identifier. |

## Outputs

| Name | Type | Description |
| ---- | ---- | ----------- |
| `policy_id` | `string` | Policy resource ID. Its presence does not confirm propagation. |
