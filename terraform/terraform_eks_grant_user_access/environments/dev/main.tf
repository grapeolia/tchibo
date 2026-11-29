module "vpc_subnets" {
  source = "../../modules/eks_user_access"

  env        = var.env
  aws_region = var.aws_region
  username   = var.username
}
