resource "kubernetes_namespace" "ns" {
  metadata { name = var.namespace }
}

resource "helm_release" "argocd" {
  name       = "argo-cd"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  namespace  = var.namespace
  version    = "6.7.12" # пример

  values = [file("${path.module}/values.yaml")]
  depends_on = [kubernetes_namespace.ns]
}
