resource "random_pet" "this" {
  length    = var.pet_length
  separator = "-"
}

resource "local_file" "config" {
  filename = "${var.output_dir}/${var.environment}-${random_pet.this.id}.conf"
  content  = <<-EOT
    environment = "${var.environment}"
    instance_id = "${random_pet.this.id}"
    replicas    = ${var.replicas}
  EOT
}
