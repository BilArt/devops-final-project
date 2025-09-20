######################
#  VPC / ECR / EKS  #
######################
module "vpc" {
  source          = "./modules/vpc"
  name            = var.project_name
  cidr            = var.vpc_cidr
  azs             = var.azs
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets
  tags            = { Project = var.project_name }
}

module "ecr" {
  source    = "./modules/ecr"
  repo_name = var.ecr_repo_name
  tags      = { Project = var.project_name }
}

module "eks" {
  source             = "./modules/eks"
  project_name       = var.project_name
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  region             = var.aws_region
  tags               = { Project = var.project_name }
}

################
#     RDS      #
################
module "rds" {
  source             = "./modules/rds"
  use_aurora         = var.use_aurora
  db_engine          = var.db_engine
  db_engine_ver      = var.db_engine_ver
  db_instance        = var.db_instance
  db_name            = var.db_name
  db_username        = var.db_username
  db_password        = var.db_password
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  tags               = { Project = var.project_name }
}

############################
# Jenkins / Argo / Monitor #
############################
module "jenkins" {
  source        = "./modules/jenkins"
  namespace     = "jenkins"
  irsa_role_arn = aws_iam_role.jenkins_irsa.arn
  aws_region    = var.aws_region
  tags          = { Project = var.project_name }
}

module "argo_cd" {
  source    = "./modules/argo_cd"
  namespace = "argocd"
  tags      = { Project = var.project_name }
}

module "monitoring" {
  source    = "./modules/monitoring"
  namespace = "monitoring"
  tags      = { Project = var.project_name }
}
