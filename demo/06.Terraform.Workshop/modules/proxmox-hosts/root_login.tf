# Вход root по паролю во всех гостях.
#
# Раньше это были provisioner'ы прямо на ресурсах контейнеров и виртуалок,
# а они отрабатывают только при создании. Из-за этого машины, поднятые до
# появления этих строк, так и остались с дефолтным PermitRootLogin
# without-password, и починить их можно было только пересозданием.
#
# Здесь то же самое вынесено в terraform_data: триггер — идентификатор гостя
# и хеш скрипта, поэтому правка скрипта догоняет уже существующие машины
# на ближайшем apply и ничего не пересоздаёт. Хеш, а не сам скрипт, чтобы
# пароль из lab_login_vm не светился в выводе plan.

resource "terraform_data" "aws_root_login" {
  triggers_replace = [
    proxmox_virtual_environment_container.aws.id,
    sha256(local.lab_login_lxc),
  ]

  connection {
    type        = "ssh"
    host        = local.aws_addr
    user        = "root"
    private_key = local.ssh_privkey
    timeout     = "3m"
  }

  provisioner "remote-exec" {
    on_failure = continue
    inline     = [local.lab_login_lxc]
  }
}

resource "terraform_data" "env_root_login" {
  count = var.env_host_count

  triggers_replace = [
    proxmox_virtual_environment_container.env[count.index].id,
    sha256(local.lab_login_lxc),
  ]

  connection {
    type        = "ssh"
    host        = local.env_addrs[count.index]
    user        = "root"
    private_key = local.ssh_privkey
    timeout     = "3m"
  }

  provisioner "remote-exec" {
    on_failure = continue
    inline     = [local.lab_login_lxc]
  }
}

resource "terraform_data" "k3s_root_login" {
  count = var.k3s_node_count

  triggers_replace = [
    proxmox_virtual_environment_vm.k3s[count.index].id,
    sha256(local.lab_login_vm),
  ]

  connection {
    type        = "ssh"
    host        = local.k3s_ips[count.index]
    user        = var.vm_user
    private_key = local.ssh_privkey
    timeout     = "5m"
  }

  provisioner "remote-exec" {
    on_failure = continue
    inline     = [local.lab_login_vm]
  }
}

resource "terraform_data" "k8s_root_login" {
  count = var.k8s_node_count

  triggers_replace = [
    proxmox_virtual_environment_vm.k8s[count.index].id,
    sha256(local.lab_login_vm),
  ]

  connection {
    type        = "ssh"
    host        = local.k8s_ips[count.index]
    user        = var.vm_user
    private_key = local.ssh_privkey
    timeout     = "5m"
  }

  provisioner "remote-exec" {
    on_failure = continue
    inline     = [local.lab_login_vm]
  }
}
