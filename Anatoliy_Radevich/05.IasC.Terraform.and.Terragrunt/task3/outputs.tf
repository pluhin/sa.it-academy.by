output "generated_files" {
  description = "Map of environment names to their generated file paths"
  value       = { for env, mod in module.env_config : env => mod.file_path }
}

output "generated_pet_ids" {
  description = "Map of environment names to their generated pet IDs"
  value       = { for env, mod in module.env_config : env => mod.pet_id }
}
