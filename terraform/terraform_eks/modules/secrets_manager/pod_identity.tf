resource "aws_iam_role" "access_secrets_manager" {
  name = "AccessSecretsManager-${local.name_suffix}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowEksPodIdentity"
        Effect = "Allow"

        Principal = {
          Service = "pods.eks.amazonaws.com"
        }

        Action = [
          "sts:AssumeRole",
          "sts:TagSession"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "access_secrets_manager" {
  role       = aws_iam_role.access_secrets_manager.name
  policy_arn = "arn:aws:iam::aws:policy/SecretsManagerReadWrite"
}

resource "aws_eks_pod_identity_association" "external_secrets" {
  cluster_name    = var.eks_name
  namespace       = "external-secrets"
  service_account = "external-secrets"
  role_arn        = aws_iam_role.access_secrets_manager.arn

  depends_on = [
    aws_iam_role_policy_attachment.access_secrets_manager
  ]
}
