variable "project_name" {
  type        = string
  description = "Nome do projeto, usado como prefixo dos recursos"
}

variable "environment" {
  type        = string
  description = "Ambiente (dev, prod)"
}

variable "account_suffix" {
  type        = string
  description = "Sufixo único para garantir nome global do bucket (ex: últimos 6 dígitos do account id)"
}
