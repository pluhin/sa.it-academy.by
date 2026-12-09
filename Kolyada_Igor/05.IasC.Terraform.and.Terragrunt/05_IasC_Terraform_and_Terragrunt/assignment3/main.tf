locals {
  environments = {
    dev = {
      file_name      = "generated_name.txt"
      pet_length     = 2
      include_header = true
    }
    stage = {
      file_name      = "generated_name.txt"
      pet_length     = 3
      include_header = true
    }
    prod = {
      file_name      = "generated_name.txt"
      pet_length     = 5
      include_header = false
    }
  }
}

module "config_file" {
  source   = "./modules/config-file"
  for_each = local.environments

  environment    = each.key
  file_name      = each.value.file_name
  pet_length     = each.value.pet_length
  include_header = each.value.include_header
}
