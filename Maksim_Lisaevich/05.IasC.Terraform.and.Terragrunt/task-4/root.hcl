generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "local" {}
provider "random" {}
EOF
}

inputs = {
  name_length = 2
}