variable "use_aurora" { type = bool }
variable "db_engine" { type = string }
variable "db_engine_ver" {
  type    = string
  default = "" # было "15.4" — теперь пусто
}
variable "db_instance" { type = string }
variable "db_name" { type = string }
variable "db_username" { type = string }
variable "db_password" { type = string }
variable "vpc_id" { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "tags" { type = map(string) }
