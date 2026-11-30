resource "aws_iam_role" "managed_nodes" {
  name = "${local.cluster_name}-managed-nodes"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "managed_nodes" {
  for_each = toset([
    "AmazonEKSWorkerNodePolicy",
    "AmazonEC2ContainerRegistryPullOnly",
    "AmazonEKS_CNI_Policy",
  ])

  role       = aws_iam_role.managed_nodes.name
  policy_arn = "arn:aws:iam::aws:policy/${each.key}"
}

resource "aws_eks_node_group" "managed" {
  cluster_name    = aws_eks_cluster.this.name
  node_group_name = "managed"
  node_role_arn   = aws_iam_role.managed_nodes.arn
  subnet_ids      = local.private_subnet_ids
  instance_types  = ["m7i-flex.large"]

  scaling_config {
    min_size     = 1
    desired_size = 1
    max_size     = 1
  }

  depends_on = [aws_iam_role_policy_attachment.managed_nodes]
}

resource "aws_eks_addon" "managed_nodes" {
  for_each = toset([
    "vpc-cni",
    "kube-proxy",
    "coredns",
    "eks-pod-identity-agent",
    "metrics-server",
  ])

  cluster_name = aws_eks_cluster.this.name
  addon_name   = each.key
}
