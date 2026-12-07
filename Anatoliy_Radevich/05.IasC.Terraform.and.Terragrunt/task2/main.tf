locals {
  # COMPUTED VALUE: UNITE PREFIX AND PET NAME
  base_identifier = "${var.file_prefix}-${random_pet.pet.id}"
  file_header     = "=== Config for ${upper(local.base_identifier)} ==="
}

resource "random_pet" "pet" {
  length    = var.pet_length
  separator = var.pet_separator
}

resource "local_file" "config_files" {
  count    = var.file_count
  filename = "${path.module}/output/${local.base_identifier}-${count.index + 1}.txt"
  content  = <<-EOT
    ${local.file_header}
    Instance index: ${count.index + 1} of ${var.file_count}
    Secret token: ${var.secret_token}
  EOT
}
