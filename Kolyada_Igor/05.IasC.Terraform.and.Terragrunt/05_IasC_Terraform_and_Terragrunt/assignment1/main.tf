resource "random_pet" "generated_name" {
  length    = 3
  separator = "-"
}

resource "local_file" "output_file" {
  filename = "${path.module}/generated_name.txt"
  content  = random_pet.generated_name.id
}
