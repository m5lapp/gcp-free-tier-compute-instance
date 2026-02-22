variable "project_id" {
  description = "The ID of the GCP project to deploy resources into"
  type        = string
}

variable "region" {
  description = "The name of the GCP region to deploy resources into"
  type        = string
  default     = "us-east1"
}

variable "zone" {
  description = "The main zone in the GCP region to deploy resources into"
  type        = string
  default     = "us-east1-c"
}

variable "boot_disk_image" {
  description = "The OS image to use for the GCE instance's boot disk"
  type        = string
  default     = "projects/fedora-coreos-cloud/global/images/family/fedora-coreos-stable"
}

variable "container_runtime_cmd" {
  description = "Container runtime command used to launch container images locally"
  type        = string
  default     = "docker"
}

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

variable "os_groups" {
  description = "OS groups to be created"
  type = list(
    object({
      name            = string
      is_system_group = bool
    })
  )
  default = []
}

variable "os_users" {
  description = "OS users to be created"
  type = list(
    object({
      name               = string
      groups             = list(string)
      ssh_authorized_key = string
      activate_linger    = bool
    })
  )
  default = [
    {
      name               = "core"
      groups             = []
      ssh_authorized_key = ""
      activate_linger    = true
    }
  ]
}

