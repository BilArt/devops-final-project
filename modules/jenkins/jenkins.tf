resource "kubernetes_namespace" "ns" {
  metadata { name = var.namespace }
}


resource "kubernetes_service_account" "jenkins" {
  metadata {
    namespace = var.namespace
    name      = var.service_account_name
    annotations = {
      "eks.amazonaws.com/role-arn" = var.irsa_role_arn
    }
  }
  depends_on = [kubernetes_namespace.ns]
}

resource "helm_release" "jenkins" {
  name       = "jenkins"
  repository = "https://charts.jenkins.io"
  chart      = "jenkins"
  namespace  = var.namespace
  version    = "5.5.5"
  values     = [file("${path.module}/values.yaml")]

  # важные зависимости
  depends_on = [kubernetes_service_account.jenkins]

  # чарт SA НЕ создаёт — используем наш
  set {
    name  = "controller.serviceAccount.create"
    value = "false"
  }
  set {
    name  = "controller.serviceAccount.name"
    value = kubernetes_service_account.jenkins.metadata[0].name
  }

  # env для удобства AWS CLI в поде
  set {
    name  = "controller.containerEnv[0].name"
    value = "AWS_REGION"
  }
  set {
    name  = "controller.containerEnv[0].value"
    value = var.aws_region
  }
  set {
    name  = "controller.containerEnv[1].name"
    value = "AWS_DEFAULT_REGION"
  }
  set {
    name  = "controller.containerEnv[1].value"
    value = var.aws_region
  }
}
