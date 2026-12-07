variable "environments" {
  description = "Map of environments with their specific configurations"
  type = map(object({
    pet_length = number
    replicas   = number
  }))
  default = {
    dev = {
      pet_length = 2
      replicas   = 1
    }
    stage = {
      pet_length = 2
      replicas   = 2
    }
    prod = {
      pet_length = 3
      replicas   = 5
    }
  }
}
