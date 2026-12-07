resource "random_pet" "pet" {
  length    = 2
  separator = "-"
}

resource "local_file" "output" {
  content  = "Generated pet name: ${random_pet.pet.id}\n"
  filename = "${path.module}/pet.txt"
}
