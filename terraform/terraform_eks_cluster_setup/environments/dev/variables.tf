# for all modules
variable "env" {
  type        = string
  description = "Environment name for name suffix convention"
}

variable "aws_region" {
  type = string
}

variable "cluster_name" {
  type = string
}
