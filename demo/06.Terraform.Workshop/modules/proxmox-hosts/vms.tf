resource "proxmox_virtual_environment_vm" "k3s" {
  count     = var.k3s_node_count
  node_name = var.node_name
  vm_id     = local.k3s_vmids[count.index]
  name      = "k3s-${local.k3s_index[count.index]}"
  pool_id   = var.pool_id
  started   = var.start_vms
  on_boot   = true

  clone {
    vm_id        = var.vm_template_id
    full         = true
    datastore_id = var.vm_datastore
  }

  cpu {
    cores   = var.vm_cores
    sockets = var.vm_sockets
    type    = var.vm_cpu_type
  }

  memory {
    dedicated = var.vm_memory
  }

  agent {
    enabled = true
  }

  initialization {
    datastore_id = var.vm_datastore

    ip_config {
      ipv4 {
        address = "${local.k3s_ips[count.index]}/${var.netmask}"
        gateway = var.gateway
      }
    }

    dns {
      domain  = var.dns_domain
      servers = [var.dns_server]
    }

    user_account {
      username = var.vm_user
      password = var.vm_password
      keys     = concat(var.vm_ssh_keys, local.ssh_keys)
    }
  }

  lifecycle {
    ignore_changes = [disk]
  }
}

resource "proxmox_virtual_environment_vm" "k8s" {
  count     = var.k8s_node_count
  node_name = var.node_name
  vm_id     = local.k8s_vmids[count.index]
  name      = "k8s-${local.k8s_index[count.index]}"
  pool_id   = var.pool_id
  started   = var.start_vms
  on_boot   = true

  clone {
    vm_id        = var.vm_template_id
    full         = true
    datastore_id = var.vm_datastore
  }

  cpu {
    cores   = var.vm_cores
    sockets = var.vm_sockets
    type    = var.vm_cpu_type
  }

  memory {
    dedicated = var.vm_memory
  }

  agent {
    enabled = true
  }

  initialization {
    datastore_id = var.vm_datastore

    ip_config {
      ipv4 {
        address = "${local.k8s_ips[count.index]}/${var.netmask}"
        gateway = var.gateway
      }
    }

    dns {
      domain  = var.dns_domain
      servers = [var.dns_server]
    }

    user_account {
      username = var.vm_user
      password = var.vm_password
      keys     = concat(var.vm_ssh_keys, local.ssh_keys)
    }
  }

  lifecycle {
    ignore_changes = [disk]
  }
}
