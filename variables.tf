variable "project_name" {
  type    = string
  default = "devops-final-project"
}

variable "aws_region" {
  type    = string
  default = "eu-north-1"
}

variable "aws_profile" {
  type    = string
  default = "default"
}

variable "kubeconfig_path" {
  type    = string
  default = "~/.kube/config"
}

# VPC
variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "azs" {
  type    = list(string)
  default = ["eu-north-1a", "eu-north-1b"]
}

variable "public_subnets" {
  type    = list(string)
  default = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "private_subnets" {
  type    = list(string)
  default = ["10.0.10.0/24", "10.0.11.0/24"]
}

# RDS
variable "db_engine" {
  type    = string
  default = "postgres"
}

variable "db_engine_ver" {
  type    = string
  default = "15.4"
}

variable "db_instance" {
  type    = string
  default = "db.t3.micro"
}

variable "db_name" {
  type    = string
  default = "appdb"
}

variable "db_username" {
  type    = string
  default = "appuser"
}

variable "db_password" {
  type    = string
  default = "ChangeMe123!" # учебно; в бою — SSM/Secrets Manager
}

variable "use_aurora" {
  type    = bool
  default = false
}

# ECR
variable "ecr_repo_name" {
  type    = string
  default = "devops-final-project-app"
}
