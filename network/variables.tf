variable "domain_name" {
  description = "Your domain name"
  type        = string
  default     = "example.com"
}

variable "firewall_allow_rules" {
  description = "A list of network protocols to allow through the firewall"
  type = map(
    object({
      ports              = list(string)
      source_ranges      = list(string)
      transport_protocol = string
    })
  )
}

variable "ip_cidr_range" {
  description = "The IP CIDR range to apply to the VPC subnetwork"
  type        = string
  default     = "10.42.0.0/20"
}

