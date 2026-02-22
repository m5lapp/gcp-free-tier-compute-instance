terraform {
  required_version = ">= 1.14.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 7.17.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

module "network" {
  source = "./network/"

  domain_name          = var.domain_name
  firewall_allow_rules = var.firewall_allow_rules
  ip_cidr_range        = var.ip_cidr_range
}

module "compute" {
  source = "./compute/"

  boot_disk_image       = var.boot_disk_image
  container_runtime_cmd = var.container_runtime_cmd
  domain_name           = var.domain_name
  firewall_allow_rules  = var.firewall_allow_rules
  os_groups             = var.os_groups
  os_users              = var.os_users
  vpc_subnet            = module.network.vpc_subnet
}

