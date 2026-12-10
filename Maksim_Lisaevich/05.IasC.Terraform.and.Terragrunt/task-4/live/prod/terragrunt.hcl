include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../modules/config-file"
}

inputs = {
  filename = "/home/max/prod_out.txt"
}
