terraform {
  required_version = ">1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket       = "tchibo-terraform-712589719239-eu-central-1"
    region       = "eu-central-1"
    key          = "tf-state-tchibo/eks_grant_user_access/dev/terraform.tfstate"
    use_lockfile = true
  }
}


provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Environment = var.env
      ManagedBy   = "terraform"
    }
  }
}
