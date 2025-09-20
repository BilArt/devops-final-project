data "aws_vpc" "this" {
  id = var.vpc_id
}

resource "aws_db_subnet_group" "this" {
  name       = "rds-subnets"
  subnet_ids = var.private_subnet_ids
}

resource "aws_security_group" "rds" {
  name        = "rds-sg"
  description = "RDS access"
  vpc_id      = var.vpc_id

  # Впускаем трафик к БД из приватных подсетей (учебный вариант)
  ingress {
    from_port   = 5432 # Postgres; если MySQL — 3306
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["10.0.10.0/24", "10.0.11.0/24"]
  }

  # Исходящий трафик разрешаем полностью
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = var.tags
}
