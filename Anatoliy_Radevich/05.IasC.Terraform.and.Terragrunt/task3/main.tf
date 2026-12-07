module "env_config" {
  for_each = var.environments
  source   = "./modules/config-file"

  environment = each.key
  pet_length  = each.value.pet_length
  replicas    = each.value.replicas
  output_dir  = "${path.module}/output"
}
