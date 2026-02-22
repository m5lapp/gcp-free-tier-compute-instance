resource "google_compute_network" "vpc_network" {
  name                    = replace(var.domain_name, ".", "-")
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
}

resource "google_compute_subnetwork" "vpc_subnet" {
  name          = replace(var.domain_name, ".", "-")
  network       = google_compute_network.vpc_network.id
  ip_cidr_range = var.ip_cidr_range
  stack_type    = "IPV4_ONLY"
}

resource "google_compute_firewall" "vpc_firewall_allow_icmp" {
  name    = "allow-icmp"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "icmp"
  }

  source_ranges = ["0.0.0.0/0"]
}

resource "google_compute_firewall" "vpc_firewall_allow_rules" {
  for_each = var.firewall_allow_rules

  name    = "allow-${each.key}"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = try(each.value.transport_protocol, "tcp")
    ports    = each.value.ports
  }

  source_ranges = each.value.source_ranges
  target_tags   = ["${each.key}"]
}

