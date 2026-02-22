# gcp-free-tier-instance

This project will stand up a basic Google Cloud Compute Engine VM instance and associated VPC network in the free tier. It uses Fedora CoreOS as the base image which automatically updates and can be customised using a [Butane file](https://coreos.github.io/butane/config-fcos-v1_6/) before installation.

## Quickstart

Create a file called `terraform.tfvars` in the root of this project and add appropriate variables to it like the following.

```sh
# The project ID of your GCP project.
project_id = "this-is-my-project"

# Your locally installed container runtime of choice (used for generating the
# Fedora CoreOS Ignition file).
container_runtime_cmd = "/usr/bin/docker"

# Your domain name.
domain_name = "example.com"

# A list of network ports to allow traffic through in the VCP firewall. You
# almost certainly need at least an SSH one.
firewall_allow_rules = {
  "ssh" = {
    ports              = ["22"]
    source_ranges      = ["0.0.0.0/0"]
    transport_protocol = "tcp"
  },
  "http" = {
    ports              = ["80"]
    source_ranges      = ["0.0.0.0/0"]
    transport_protocol = "tcp"
  },
  "https" = {
    ports              = ["443"]
    source_ranges      = ["0.0.0.0/0"]
    transport_protocol = "tcp"
  },
  "postgres" = {
    ports              = ["5432"]
    source_ranges      = ["0.0.0.0/0"]
    transport_protocol = "tcp"
  },
}

# A list of operating system groups to create.
os_groups = [
  {
    name            = "acmesh"
    is_system_group = false
  }
]

# A list of operating system users to create. You can generate any SSH keys you
# need by running `ssh-keygen -t ed25519 -C "USERNAME"`. You can use the empty
# string to not set an SSH key for a user (e.g. if you wish to use sudo). The
# `activate_linger` # flag can be used to turn linger on for that user in
# Systemd.
os_users = [
  {
    name               = "core"
    groups             = []
    ssh_authorized_key = "ssh-ed25519 AAAAC3...tg4T3 core"
    activate_linger    = false
  }, {
    name               = "database"
    groups             = []
    ssh_authorized_key = ""
    activate_linger    = true
  }, {
    name               = "webserver"
    groups             = ["acmesh"]
    ssh_authorized_key = "ssh-ed25519 AAAAC3...59pba webserver"
    activate_linger    = true
  },
]
```

Assuming you have [Taskfile installed](https://taskfile.dev/) and are logged in to the [GCP CLI](https://docs.cloud.google.com/sdk/docs/install-sdk), you can then run the following commands to deploy the infrastructure.

```sh
task plan

task apply
```

The external IP address of your new instance will be printed out at the end of the output. You can then SSH to your new instance as follows:

```sh
ssh -i /path/to/keyfile ${USERNAME}@${IP_ADDRESS}
```

