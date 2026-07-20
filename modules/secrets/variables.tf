variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "api_key_placeholder" {
  type        = string
  default     = "CHANGE_ME"
  description = "Valor inicial do secret; atualize manualmente via console ou CLI depois do apply"
  sensitive   = true
}
