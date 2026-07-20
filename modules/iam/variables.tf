variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "bucket_arn" {
  type        = string
  description = "ARN do bucket S3 que o Glue vai acessar"
}
