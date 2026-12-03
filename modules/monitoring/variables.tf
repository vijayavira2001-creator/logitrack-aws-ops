variable "name" {
  type = string
}

variable "alert_email" {
  type        = string
  description = "Email that receives SNS alarm notifications"
}

variable "asg_name" {
  type = string
}

variable "alb_arn_suffix" {
  type = string
}

variable "tg_arn_suffix" {
  type = string
}

variable "db_identifier" {
  type = string
}

variable "db_connection_threshold" {
  type        = number
  default     = 30
  description = "Alarm when DB connections exceed this (max_connections is 40)"
}

variable "region" {
  type    = string
  default = "ap-south-1"
}