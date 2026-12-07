variable "environment" {
  type        = string
  description = "Environment name (dev, stage, prod)"
}

variable "file_name" {
  type        = string
  description = "Output file name"
  default     = "generated_name.txt"

  validation {
    condition     = can(regex("^[a-z0-9_-]+\\.txt$", var.file_name))
    error_message = "file_name must end in .txt."
  }
}

variable "pet_length" {
  type    = number
  default = 3
}

variable "include_header" {
  type    = bool
  default = true
}
