output "generated_pet_name" {
  description = "The generated random pet name"
  value       = random_pet.pet.id
}

output "computed_identifier" {
  description = "Computed base identifier from locals"
  value       = local.base_identifier
}

output "created_files" {
  description = "List of paths to the created files"
  value       = local_file.config_files[*].filename
}

output "masked_secret" {
  description = "Sensitive variable output (will be hidden in CLI)"
  value       = var.secret_token
  sensitive   = true
}
