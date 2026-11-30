locals {
  controller_sa      = "aws-load-balancer-controller"
  controller_chart   = "1.14.0"
  controller_iam_tag = "v2.14.1"
}

resource "aws_iam_role" "controller" {
  name = "${var.cluster_name}-load-balancer-controller"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "pods.eks.amazonaws.com" }
      Action    = ["sts:AssumeRole", "sts:TagSession"]
    }]
  })
}

resource "aws_iam_role_policy" "controller" {
  name   = "AWSLoadBalancerController"
  role   = aws_iam_role.controller.name
  policy = data.http.controller_policy.response_body
}

resource "aws_eks_pod_identity_association" "controller" {
  cluster_name    = var.cluster_name
  namespace       = "kube-system"
  service_account = local.controller_sa
  role_arn        = aws_iam_role.controller.arn
}

resource "helm_release" "aws_load_balancer_controller" {
  name       = local.controller_sa
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  version    = local.controller_chart
  namespace  = "kube-system"
  timeout    = 600

  values = [yamlencode({
    clusterName  = var.cluster_name
    region       = var.aws_region
    vpcId        = var.vpc_id
    replicaCount = 1
    serviceAccount = {
      create = true
      name   = local.controller_sa
    }
  })]

  depends_on = [
    aws_iam_role_policy.controller,
    aws_eks_pod_identity_association.controller,
  ]
}

resource "helm_release" "nginx" {
  name             = "nginx-ingress"
  repository       = "oci://ghcr.io/nginx/charts"
  chart            = "nginx-ingress"
  version          = "2.9.1"
  namespace        = "nginx-ingress"
  create_namespace = true
  timeout          = 900

  values = [yamlencode({
    controller = {
      ingressClass = {
        name = "nginx"
      }
      service = {
        type              = "LoadBalancer"
        loadBalancerClass = "service.k8s.aws/nlb"
        annotations = {
          "service.beta.kubernetes.io/aws-load-balancer-scheme" = "internet-facing"
        }
      }
    }
  })]

  depends_on = [helm_release.aws_load_balancer_controller]
}
