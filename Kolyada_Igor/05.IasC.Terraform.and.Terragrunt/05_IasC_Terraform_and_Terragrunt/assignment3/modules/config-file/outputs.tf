output "file_path" {
  value = local_file.file.filename
}

output "pet_name" {
  value = random_pet.name.id
}
