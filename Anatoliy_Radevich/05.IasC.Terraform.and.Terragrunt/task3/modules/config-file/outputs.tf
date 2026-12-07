output "file_path" {
  description = "Path to the generated configuration file"
  value       = local_file.config.filename
}

output "pet_id" {
  description = "Generated random pet ID for this environment"
  value       = random_pet.this.id
}
