output "file_paths" {
  description = "Map of environment to file path"
  value = {
    for env, mod in module.config_file : env => mod.file_path
  }
}

output "pet_names" {
  description = "Map of environment to generated pet name"
  value = {
    for env, mod in module.config_file : env => mod.pet_name
  }
}
