provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile
}

# Вторая фаза: после создания EKS и выполнения
# aws eks update-kubeconfig — эти провайдеры будут работать с kubeconfig
provider "kubernetes" {
  config_path = pathexpand(var.kubeconfig_path)
}

provider "helm" {
  kubernetes {
    config_path = pathexpand(var.kubeconfig_path)
  }
}
