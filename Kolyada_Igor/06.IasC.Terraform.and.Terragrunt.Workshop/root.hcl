generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<TFEOF
provider "proxmox" {
  endpoint = "https://178.124.206.48:8006/"
  insecure = true
}
TFEOF
}
