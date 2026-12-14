locals {
  common_inputs = {
    pet_length     = 3
    include_header = true
  }
}

generate "provider" {
  path      = "providers.tf"
  if_exists = "overwrite_terragrunt"

  contents = <<-EOF
    terraform {
      required_providers {
        local  = { source = "hashicorp/local",  version = "~> 2.5" }
        random = { source = "hashicorp/random", version = "~> 3.6" }
      }
    }
  EOF
}

inputs = local.common_inputs
