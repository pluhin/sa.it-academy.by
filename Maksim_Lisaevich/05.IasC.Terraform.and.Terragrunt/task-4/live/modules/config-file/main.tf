resource "random_pet" "my_pet" {
  length    = var.name_length
  separator = "-"
}

resource "local_file" "out_file" {
  content  = local.file_content
  filename = var.filename
}
