output "cluster_name" { value = module.eks.cluster_name }

# URL OIDC-issuer (то, что без ARN)
output "oidc_provider" {
  description = "EKS cluster OIDC issuer URL"
  value       = module.eks.cluster_oidc_issuer_url
}

# ARN OIDC-провайдера (создаётся, когда enable_irsa = true)
output "oidc_provider_arn" {
  description = "IAM OIDC provider ARN"
  value       = module.eks.oidc_provider_arn
}
