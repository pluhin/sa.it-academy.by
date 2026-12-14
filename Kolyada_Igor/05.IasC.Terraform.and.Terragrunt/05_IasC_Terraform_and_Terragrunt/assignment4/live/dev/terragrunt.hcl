include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../assignment3/modules/config-file"
}

inputs = {
  environment = "dev"
  file_name   = "generated_name.txt"
  pet_length  = 2
}
