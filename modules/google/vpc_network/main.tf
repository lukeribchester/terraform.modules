resource "google_compute_network" "main" {
  project                 = var.project_id
  name                    = var.name
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
  deletion_policy         = "DELETE"

  lifecycle {
    precondition {
      condition     = length(local.invalid_ranges) == 0
      error_message = "Invalid ranges in ${join(", ", local.invalid_ranges)}. Use canonical RFC 1918 IPv4 CIDRs with no host bits and prefixes up to /29 for subnets or /24 for Private Services Access."
    }

    precondition {
      condition     = length(local.overlapping_ranges) == 0
      error_message = "IPv4 ranges overlap for ${join(", ", local.overlapping_ranges)}. Use distinct, non-overlapping ranges."
    }
  }
}

resource "google_compute_subnetwork" "main" {
  for_each = var.subnets

  project                  = var.project_id
  name                     = each.key
  network                  = google_compute_network.main.id
  region                   = each.value.region
  ip_cidr_range            = each.value.ip_cidr_range
  stack_type               = "IPV4_ONLY"
  private_ip_google_access = each.value.private_ip_google_access
  deletion_policy          = "DELETE"
}

resource "google_compute_global_address" "main" {
  count = var.private_services_access == null ? 0 : 1

  project         = var.project_id
  name            = var.private_services_access.name
  network         = google_compute_network.main.id
  address_type    = "INTERNAL"
  purpose         = "VPC_PEERING"
  address         = local.ranges.private_services_access.address
  prefix_length   = local.ranges.private_services_access.prefix_length
  deletion_policy = "DELETE"
}

resource "google_service_networking_connection" "main" {
  count = length(google_compute_global_address.main)

  network                 = google_compute_network.main.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.main[count.index].name]
  deletion_policy         = "DELETE"
}
