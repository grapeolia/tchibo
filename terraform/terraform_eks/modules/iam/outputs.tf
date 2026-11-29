output "eks_auto_cluster_role_arn" {
  value = aws_iam_role.eks_auto_cluster_role.arn
}

output "eks_auto_node_role_arn" {
  value = aws_iam_role.eks_auto_node_role.arn
}
