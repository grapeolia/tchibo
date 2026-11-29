# for all modules
variable "env" {
  type        = string
  description = "Environment name for name suffix convention"
}

variable "aws_region" {}

variable "username" {
  type        = string
  description = "Existing IAM username to grant cluster access."
  validation {
    condition     = length(trimspace(var.username)) > 0
    error_message = "username must not be empty."
  }
}
