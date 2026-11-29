resource "aws_eks_addon" "metrics_server" {
  cluster_name  = aws_eks_cluster.this.name
  addon_name    = "metrics-server"
  addon_version = "v0.9.0-eksbuild.11"

  resolve_conflicts_on_create = "OVERWRITE"

  namespace_config {
    namespace = "kube-system"
  }

  depends_on = [
    aws_eks_cluster.this
  ]
}
