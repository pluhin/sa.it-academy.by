resource "proxmox_virtual_environment_container" "aws" {
  node_name     = var.node_name
  vm_id         = local.aws_vmid
  pool_id       = var.pool_id
  unprivileged  = true
  started       = var.start_containers
  start_on_boot = true

  operating_system {
    template_file_id = var.aws.template
    type             = "ubuntu"
  }

  cpu {
    cores = var.aws.cores
  }

  memory {
    dedicated = var.aws.memory
    swap      = var.aws.swap
  }

  disk {
    datastore_id = var.aws.storage
    size         = var.aws.disk
  }

  network_interface {
    name   = "eth0"
    bridge = var.bridge
  }

  initialization {
    hostname = "${var.aws.hostname}-${var.student_id}"

    ip_config {
      ipv4 {
        address = local.aws_ip
        gateway = var.gateway
      }
    }

    dns {
      servers = [var.dns_server]
    }

    user_account {
      password = var.lxc_password
      keys     = local.ssh_keys
    }
  }
}

resource "proxmox_virtual_environment_container" "env" {
  count = var.env_host_count

  node_name     = var.node_name
  vm_id         = local.env_vmids[count.index]
  pool_id       = var.pool_id
  unprivileged  = true
  started       = var.start_containers
  start_on_boot = true

  operating_system {
    template_file_id = var.env_hosts.template
    type             = "ubuntu"
  }

  cpu {
    cores = var.env_hosts.cores
  }

  memory {
    dedicated = var.env_hosts.memory
    swap      = var.env_hosts.swap
  }

  disk {
    datastore_id = var.env_hosts.storage
    size         = var.env_hosts.disk
  }

  network_interface {
    name   = "eth0"
    bridge = var.bridge
  }

  initialization {
    hostname = "${var.env_hosts.hostname}-${local.pair[count.index]}"

    ip_config {
      ipv4 {
        address = local.env_ips[count.index]
        gateway = var.gateway
      }
    }

    dns {
      servers = [var.dns_server]
    }

    user_account {
      password = var.lxc_password
      keys     = local.ssh_keys
    }
  }
}
