include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../assignment3/modules/config-file"
}

inputs = {
  environment    = "prod"
  file_name      = "generated_name.txt"
  pet_length     = 5
  include_header = false
}
