locals {
  name_suffix  = "tf-${var.env}"
  cluster_name = "tchibo-cluster-${local.name_suffix}"
  private_subnet_ids = jsondecode(
    data.aws_ssm_parameter.private_subnet_ids.value
  )
}

resource "aws_eks_cluster" "this" {
  name     = local.cluster_name
  version  = "1.36"
  role_arn = var.eks_auto_cluster_role_arn

  tags = {
    Name = local.cluster_name
  }

  enabled_cluster_log_types = []

  vpc_config {
    subnet_ids                = local.private_subnet_ids
    security_group_ids        = []
    endpoint_public_access    = true
    endpoint_private_access   = true
    public_access_cidrs       = ["0.0.0.0/0"]
    control_plane_egress_mode = "AWS_MANAGED"
  }

  compute_config {
    enabled = false
  }

  kubernetes_network_config {
    ip_family = "ipv4"

    elastic_load_balancing {
      enabled = false
    }
  }

  storage_config {
    block_storage {
      enabled = false
    }
  }

  bootstrap_self_managed_addons = false

  upgrade_policy {
    support_type = "STANDARD"
  }

  access_config {
    bootstrap_cluster_creator_admin_permissions = true
    authentication_mode                         = "API"
  }

  zonal_shift_config {
    enabled = false
  }

  deletion_protection = false
}
