module "vpc_subnets" {
  source = "../../modules/vpc_subnets"

  env        = var.env
  aws_region = var.aws_region
}
