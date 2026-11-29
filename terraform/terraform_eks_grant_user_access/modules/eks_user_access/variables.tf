variable "aws_region" {
  type = string
}

variable "env" {
  type        = string
  description = "Environment name for name suffix convention"
}

variable "username" {
  type        = string
  description = "User to grant the eks access for"
}
