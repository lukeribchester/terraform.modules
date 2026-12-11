output "name" {
  description = "Name of the bucket."
  value       = google_storage_bucket.main.name
}

output "url" {
  description = "Cloud Storage URL of the bucket in gs://<bucket-name> format."
  value       = google_storage_bucket.main.url
}
