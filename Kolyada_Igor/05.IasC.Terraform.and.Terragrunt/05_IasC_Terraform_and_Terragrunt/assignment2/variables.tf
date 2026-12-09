variable "file_name" {
  description = "Name of the generated output file"
  type        = string
  default     = "generated_name.txt"

  validation {
    condition     = can(regex("^[a-z0-9_-]+\\.txt$", var.file_name))
    error_message = "file_name must end in .txt and contain only lowercase letters, digits, underscores, or hyphens."
  }
}

variable "pet_length" {
  description = "Number of words in the generated pet name"
  type        = number
  default     = 3

  validation {
    condition     = var.pet_length >= 2 && var.pet_length <= 5
    error_message = "pet_length must be between 2 and 5."
  }
}

variable "secret_token" {
  description = "Example sensitive value"
  type        = string
  sensitive   = true
  # default отсутствует — значение нужно передавать при запуске
}

variable "environment" {
  description = "Deployment environment label"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "environment must be one of: dev, stage, prod."
  }
}
