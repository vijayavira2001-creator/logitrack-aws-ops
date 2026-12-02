variable "name" {
  type = string
}

variable "secret_arns" {
  type        = list(string)
  default     = []
  description = "Secrets Manager ARNs the EC2 role may read"
}
