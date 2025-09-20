variable "project_name" { type = string  default = "" }
variable "aws_region"   { type = string  default = "" }
variable "aws_profile"  { type = string  default = "" }
variable "kubeconfig_path" { type = string default = "~/.kube/config" }

# VPC базовые переменные
variable "vpc_cidr" { type = string default = "10.0.0.0/16" }
variable "azs" { type = list(string) default = ["a", "b"] }
variable "public_subnets"  { type = list(string) default = ["10.0.0.0/24", "10.0.1.0/24"] }
variable "private_subnets" { type = list(string) default = ["10.0.10.0/24","10.0.11.0/24"] }

# RDS (заглушки — подставь реальные значения по задаче)
variable "db_engine"      { type = string default = "postgres" } # или "mysql"
variable "db_engine_ver"  { type = string default = "15.4" }     # пример
variable "db_instance"    { type = string default = "db.t3.micro" }
variable "db_name"        { type = string default = "appdb" }
variable "db_username"    { type = string default = "appuser" }
variable "db_password"    { type = string default = "ChangeMe123!" } # замени в секрете/SSM
variable "use_aurora"     { type = bool   default = false }

# ECR
variable "ecr_repo_name"  { type = string default = "-app" }
