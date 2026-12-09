resource "random_pet" "name" {
  length = var.pet_length
}

resource "local_file" "file" {
  filename = "${path.root}/${var.environment}-${var.file_name}"

  # Используем join для формирования многострочного текста без проблем с парсером
  content = var.include_header ? join("\n", [
    "env=${var.environment}",
    "pet=${random_pet.name.id}"
  ]) : random_pet.name.id
}
