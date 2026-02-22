data "local_file" "butane_file_template" {
  filename = "${path.module}/templates/user-data.bu"
}

resource "local_file" "butane_file" {
  content = templatefile(
    data.local_file.butane_file_template.filename,
    {
      hostname  = "vm-00.${var.domain_name}"
      os_groups = var.os_groups
      os_users  = var.os_users
    }
  )
  filename        = "${path.module}/files/user-data.bu"
  file_permission = "0640"
  depends_on      = [data.local_file.butane_file_template]
}

resource "null_resource" "user_data" {
  depends_on = [local_file.butane_file]

  provisioner "local-exec" {
    interpreter = ["/usr/bin/env", "bash", "-c"]
    command     = <<EOT
      ${var.container_runtime_cmd} container run \
          --interactive --rm \
          quay.io/coreos/butane:release \
              --pretty --strict \
              < ${local_file.butane_file.filename} \
              > ${path.module}/files/user-data.ign
    EOT
  }

  triggers = {
    butane_file_hash = sha256(local_file.butane_file.content)
  }
}

data "local_file" "ignition_file" {
  depends_on = [null_resource.user_data]
  filename   = "${path.module}/files/user-data.ign"
}

resource "google_compute_instance" "vm_instance" {
  name = "vm-00"

  boot_disk {
    initialize_params {
      size         = 30
      type         = "pd-standard"
      image        = var.boot_disk_image
      architecture = "X86_64"
    }
  }

  machine_type              = "e2-micro"
  allow_stopping_for_update = true

  network_interface {
    subnetwork = var.vpc_subnet
    access_config {
      network_tier = "STANDARD"
    }
  }

  deletion_protection = false
  hostname            = "vm-00.${var.domain_name}"
  metadata = {
    user-data = data.local_file.ignition_file.content
    ssh-keys = join(
      "\n",
      [
        for u in var.os_users : "${u.name}:${u.ssh_authorized_key}"
        if u.ssh_authorized_key != ""
        && u.ssh_authorized_key != null
      ]
    )
  }

  scheduling {
    on_host_maintenance = "MIGRATE"
    automatic_restart   = true
    provisioning_model  = "STANDARD"
  }

  tags = keys(var.firewall_allow_rules)

}

