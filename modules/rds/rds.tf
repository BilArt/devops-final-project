# Упрощенный одиночный RDS (если use_aurora=false)
resource "aws_db_instance" "this" {
  count                       = var.use_aurora ? 0 : 1
  identifier                  = "appdb"
  engine                      = var.db_engine
  engine_version              = var.db_engine_ver
  instance_class              = var.db_instance
  db_name                     = var.db_name
  username                    = var.db_username
  password                    = var.db_password
  db_subnet_group_name        = aws_db_subnet_group.this.name
  vpc_security_group_ids      = [aws_security_group.rds.id]
  skip_final_snapshot         = true
  publicly_accessible         = false
  deletion_protection         = false
  allocated_storage           = 20
  storage_type                = "gp3"
  apply_immediately           = true
  multi_az                    = false
  backup_retention_period     = 1
  performance_insights_enabled = false
  tags = var.tags
}
