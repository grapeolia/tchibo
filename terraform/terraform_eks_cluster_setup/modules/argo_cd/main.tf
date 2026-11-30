resource "helm_release" "argo_cd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = "10.19.0"
  namespace        = "argocd"
  create_namespace = true
  timeout          = 900

  values = [yamlencode({
    global = {
      domain = "argocd.tchibo.pp.ua"
    }

    configs = {
      params = {
        "server.insecure" = "true"
      }
    }

    server = {
      ingress = {
        enabled          = true
        ingressClassName = "nginx"
        tls              = true

        annotations = {
          "cert-manager.io/issuer"                    = "argocd-letsencrypt"
          "acme.cert-manager.io/http01-edit-in-place" = "true"
        }
      }
    }

    extraObjects = [{
      apiVersion = "cert-manager.io/v1"
      kind       = "Issuer"
      metadata   = { name = "argocd-letsencrypt", namespace = "argocd" }

      spec = {
        acme = {
          server              = "https://acme-v02.api.letsencrypt.org/directory"
          privateKeySecretRef = { name = "argocd-letsencrypt-account" }

          solvers = [{
            http01 = { ingress = { ingressClassName = "nginx" } }
          }]
        }
      }
    }]
  })]
}

