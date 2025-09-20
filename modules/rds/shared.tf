data "aws_vpc" "this" { id = var.vpc_id }

resource "aws_db_subnet_group" "this" {
  name       = "rds-subnets"
  subnet_ids = var.private_subnet_ids
}

resource "aws_security_group" "rds" {
  name        = "rds-sg"
  description = "RDS access"
  vpc_id      = var.vpc_id
  # Добавь ingress по своей сети/подсетям/SG приложений
  egress { from_port = 0 to_port = 0 protocol = "-1" cidr_blocks = ["0.0.0.0/0"] }
  tags = var.tags
}
