resource "aws_secretsmanager_secret" "api_credentials" {
  name        = "${var.project_name}-api-credentials-${var.environment}"
  description = "Credenciais/keys de APIs públicas usadas na ingestão bronze"
}

resource "aws_secretsmanager_secret_version" "api_credentials" {
  secret_id = aws_secretsmanager_secret.api_credentials.id
  secret_string = jsonencode({
    api_key = var.api_key_placeholder
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}
