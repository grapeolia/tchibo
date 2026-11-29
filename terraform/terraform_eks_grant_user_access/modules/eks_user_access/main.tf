locals {
  name_suffix  = "tf-${var.env}"
  cluster_name = "tchibo-cluster-${local.name_suffix}"
}

resource "aws_eks_access_entry" "this" {
  cluster_name  = local.cluster_name
  principal_arn = data.aws_iam_user.this.arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "this" {
  cluster_name  = aws_eks_access_entry.this.cluster_name
  principal_arn = aws_eks_access_entry.this.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}
