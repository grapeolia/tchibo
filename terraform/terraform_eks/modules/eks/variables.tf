variable "env" {
  type        = string
  description = "Environment name for name suffix convention"
}

variable "aws_region" {
  type = string
}

variable "eks_auto_cluster_role_arn" {
  type = string
}

variable "eks_auto_node_role_arn" {
  type = string
}
