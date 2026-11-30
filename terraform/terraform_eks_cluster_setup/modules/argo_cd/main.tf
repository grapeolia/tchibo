resource "helm_release" "argo_cd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = "10.19.0"
  namespace        = "argocd"
  create_namespace = true
  timeout          = 900

  values = [yamlencode({
    server = {
      ingress = { enabled = false }
    }
  })]
}
