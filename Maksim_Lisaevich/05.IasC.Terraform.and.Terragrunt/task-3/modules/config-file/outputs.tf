output "pet_name" {
  description = "generated pet name"
  value = random_pet.my_pet.id
}

output "filename" {
  value = local_file.out_file.filename
}