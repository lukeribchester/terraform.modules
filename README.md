# Terraform Modules

A collection of reusable Terraform modules organized by cloud provider.

## Usage

Choose a module from the tables below. Replace `<module-path>` with its path from
the repository root and `<release-tag>` with a specific release tag. Add the
module’s required inputs inside the block.

```hcl
module "example" {
  source = "git@github.com:lukeribchester/terraform.modules.git//<module-path>?ref=<release-tag>"
}
```

## Providers

### Google Cloud

| Module | Description |
| ------ | ----------- |
| [Artifact Registry Repository](modules/google/artifact_registry_repository) | Stores images or packages and manages repository access. |
| [Cloud Run Service](modules/google/cloud_run_service) | Runs a container with a dedicated identity and explicit access grants. |
| [Organization Policy](modules/google/org_policy) | Manages a boolean organization policy. |
| [Project](modules/google/project) | Creates a project, links billing, and enables APIs. |
| [Storage Bucket](modules/google/storage_bucket) | Creates a private Cloud Storage bucket. |
| [VPC Network](modules/google/vpc_network) | Creates a custom VPC with regional subnets and optional Private Services Access. |
| [Workload Identity Pool](modules/google/iam_workload_identity_pool) | Federates external workloads through an OIDC provider. |
