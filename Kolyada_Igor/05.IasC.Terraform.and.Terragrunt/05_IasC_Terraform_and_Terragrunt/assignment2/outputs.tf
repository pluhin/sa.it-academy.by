output "pet_name" {
  description = "The generated random pet name"
  value       = random_pet.generated_name.id
}

output "file_path" {
  description = "Absolute path of the written file"
  value       = local_file.output_file.filename
}

output "file_content" {
  description = "Content written into the file"
  value       = local_file.output_file.content
}

output "environment_label" {
  description = "Environment used for this run"
  value       = var.environment
}

output "secret_token" {
  description = "Sensitive example; redacted in CLI output"
  value       = var.secret_token
  sensitive   = true
}
