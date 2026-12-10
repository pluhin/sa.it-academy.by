variable "filename" {
  description = "name of outputfile"
  type        = string
  default = "pet_name.txt"
  sensitive   = true
}

variable "name_length" {
    description = "pet name length"
    type = number

    validation {
        condition     = var.name_length >= 1
        error_message = "length must be >=1"
    }
}
