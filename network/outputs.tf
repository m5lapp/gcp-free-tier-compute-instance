output "vpc_subnet" {
  description = "The GCE network subnet in the primary region"
  value       = google_compute_subnetwork.vpc_subnet.name
}
