variable "pet_length" {
  description = "Number of words in the generated pet name"
  type        = number
  default     = 2
}

variable "pet_separator" {
  description = "Separator between words in pet name"
  type        = string
  default     = "-"
}

variable "file_prefix" {
  description = "Prefix for generated file names"
  type        = string
  default     = "server"
}

variable "file_count" {
  description = "Number of files to generate (must be between 1 and 5)"
  type        = number
  default     = 2

  validation {
    condition     = var.file_count >= 1 && var.file_count <= 5
    error_message = "The file_count value must be between 1 and 5."
  }
}

variable "secret_token" {
  description = "Sensitive token written into the configuration files"
  type        = string
  sensitive   = true
  default     = "super-secret-default-token"
}
