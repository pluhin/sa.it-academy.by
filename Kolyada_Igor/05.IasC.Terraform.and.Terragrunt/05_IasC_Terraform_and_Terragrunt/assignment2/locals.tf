locals {
  output_name       = "${var.environment}-${var.file_name}"
  content_preview   = "pet-length=${var.pet_length}; env=${var.environment}"
  safe_display_name = upper(replace(var.file_name, ".txt", ""))
}
