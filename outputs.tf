output "ecr_repo_url" {
  value = module.ecr.repository_url
}
output "vpc_id" {
  value = module.vpc.vpc_id
}
output "eks_cluster_name" {
  value = module.eks.cluster_name
}

# RDS endpoint из модуля rds
output "rds_endpoint" {
  value = module.rds.rds_endpoint
}
