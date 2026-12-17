output "pet_name" {
  description = "generated pet name"
  value = random_pet.my_pet.id
}
