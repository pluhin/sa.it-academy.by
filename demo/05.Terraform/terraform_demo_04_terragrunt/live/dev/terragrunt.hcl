include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../terraform_demo_03_module/modules/lab-host"
}

inputs = {
  name     = "dev-host"
  demo_id  = 21
  hostname = "tf-dev"
  cores    = 1
  memory   = 512
}
