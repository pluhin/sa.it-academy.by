variable "environment" {
  description = "Environment name (e.g. dev, stage, prod)"
  type        = string
}

variable "pet_length" {
  description = "Number of words in the generated pet name"
  type        = number
  default     = 2
}

variable "output_dir" {
  description = "Directory where the generated config file will be saved"
  type        = string
}

variable "replicas" {
  description = "Number of replica entries in the config"
  type        = number
  default     = 1
}
