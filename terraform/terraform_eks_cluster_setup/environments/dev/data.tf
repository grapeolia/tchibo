locals {
  name_suffix  = "tf-${var.env}"
  cluster_name = "${var.cluster_name}-${local.name_suffix}"
}

data "aws_eks_cluster" "this" {
  name = local.cluster_name
}
