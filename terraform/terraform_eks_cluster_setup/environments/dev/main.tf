module "eks_ingress" {
  source = "../../modules/eks_ingress"

  aws_region   = var.aws_region
  cluster_name = data.aws_eks_cluster.this.name
  vpc_id       = data.aws_eks_cluster.this.vpc_config[0].vpc_id
}

module "cert_manager" {
  source     = "../../modules/cert_manager"
  depends_on = [module.eks_ingress]
}

module "external_secrets" {
  source       = "../../modules/external_secrets"
  cluster_name = data.aws_eks_cluster.this.name
  env          = var.env
  depends_on   = [module.eks_ingress]
}

module "argo_cd" {
  source     = "../../modules/argo_cd"
  depends_on = [module.eks_ingress, module.cert_manager]
}
