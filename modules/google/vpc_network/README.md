# VPC Network

## Purpose

Creates a custom-mode IPv4 VPC with regional dynamic routing, named subnets,
and optional Private Services Access.

## Usage

Use Terraform 1.9.0 or later and configure `hashicorp/google` 8.12.0 or later in
the caller. Include `compute.googleapis.com` in the [Project](../project)
module's `services`. Add `servicenetworking.googleapis.com` for Private Services
Access. Pass `module.project.project_id` as `project_id`.

From the repository root, replace the example project ID with your own.

```hcl
module "vpc_network" {
  source = "./modules/google/vpc_network"

  project_id = "example-infra-42"
  name       = "example-vpc"

  subnets = {
    app = {
      region        = "europe-west4"
      ip_cidr_range = "10.10.0.0/24"
    }
    worker = {
      region        = "europe-west4"
      ip_cidr_range = "10.10.1.0/24"
    }
  }

  private_services_access = {
    name          = "managed-services"
    ip_cidr_range = "10.20.0.0/16"
  }
}
```

Private Google Access lets VMs without external IP addresses reach Google APIs.
Private Services Access connects the VPC to supported managed services over
private IP addresses.

Resources that require the private connection should use `peering_name` or
set `depends_on = [module.vpc_network]`. The network ID alone does not wait for
the connection. Deleting a connection still in use can fail.

## Inputs

Use non-overlapping RFC 1918 IPv4 CIDRs with no host bits set. The longest
prefix is `/29` for subnets and `/24` for the reserved range.

| Name | Type | Default | Description |
| ---- | ---- | ------- | ----------- |
| `name` | `string` | Required | VPC network name. |
| `private_services_access` | `object` | `null` | Set `name` and `ip_cidr_range` to reserve a range and create the private connection. |
| `project_id` | `string` | Required | ID of the project that owns the VPC. |
| `subnets` | `map(object)` | `{}` | Each key is the subnet name. Set `region` and `ip_cidr_range`. Optional `private_ip_google_access` defaults to `true`. |

## Outputs

| Name | Type | Description |
| ---- | ---- | ----------- |
| `network_id` | `string` | VPC network resource ID. |
| `peering_name` | `string` or `null` | Peering name when Private Services Access is enabled. |
| `reserved_range_name` | `string` or `null` | Reserved range name when Private Services Access is enabled. |
| `subnet_ids` | `map(string)` | Subnet resource IDs keyed by subnet name. |
