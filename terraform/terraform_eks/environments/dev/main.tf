module "iam" {
  source = "../../modules/iam"

  env        = var.env
  aws_region = var.aws_region
}

module "eks" {
  source = "../../modules/eks"

  env                       = var.env
  aws_region                = var.aws_region
  eks_auto_cluster_role_arn = module.iam.eks_auto_cluster_role_arn
  eks_auto_node_role_arn    = module.iam.eks_auto_node_role_arn
}

module "secrets_manager" {
  source = "../../modules/secrets_manager"

  env        = var.env
  aws_region = var.aws_region
  eks_name   = module.eks.eks_name
}
