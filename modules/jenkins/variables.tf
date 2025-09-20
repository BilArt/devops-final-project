variable "namespace" {
  type = string
}

variable "irsa_role_arn" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "service_account_name" {
  type    = string
  default = "jenkins"
}
