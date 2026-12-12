output "network_id" {
  description = "Resource ID of the VPC network."
  value       = google_compute_network.main.id
}

output "peering_name" {
  description = "Name of the Private Services Access peering, or null when disabled."
  value       = one(google_service_networking_connection.main[*].peering)
}

output "reserved_range_name" {
  description = "Name of the range reserved for Private Services Access, or null when disabled."
  value       = one(google_compute_global_address.main[*].name)
}

output "subnet_ids" {
  description = "Subnet resource IDs keyed by subnet name."
  value       = tomap({ for name, subnet in google_compute_subnetwork.main : name => subnet.id })
}
