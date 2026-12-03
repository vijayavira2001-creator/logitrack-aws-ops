variable "name" {
  type = string
}

variable "db_subnet_ids" {
  type = list(string)
}

variable "db_sg_id" {
  type = string
}

variable "db_name" {
  type    = string
  default = "logitrack"
}

variable "db_username" {
  type    = string
  default = "logiadmin"
}

variable "instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "allocated_storage" {
  type    = number
  default = 20
}

variable "multi_az" {
  type    = bool
  default = false
}

variable "backup_retention_days" {
  type    = number
  default = 7
}

variable "max_connections" {
  type    = number
  default = 40
}

variable "skip_final_snapshot" {
  type    = bool
  default = true
}
