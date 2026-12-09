resource "random_pet" "generated_name" {
  length    = var.pet_length
  separator = "-"
}

resource "local_file" "output_file" {
  filename = "${path.module}/${local.output_name}"
  content  = <<-EOT
    pet=${random_pet.generated_name.id}
    env=${var.environment}
    preview=${local.content_preview}
  EOT
}
