terraform {
  backend "s3" {
    bucket         = "devops-final-project-tfstate-eu-north-1"
    key            = "global/terraform.tfstate"
    region         = "eu-north-1"
    dynamodb_table = "devops-final-project-tf-lock"
    encrypt        = true
  }
}
