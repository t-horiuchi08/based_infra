output "rds_credentials_arn" {
  description = "The ARN of the RDS credentials secret in Secrets Manager"
  value       = aws_secretsmanager_secret.rds_credentials.arn
}
output "rds_credentials_version_id" {
  value = aws_secretsmanager_secret_version.rds_credentials_version.version_id
}
output "rds_credentials_version_arn" {
  value = aws_secretsmanager_secret_version.rds_credentials_version.arn
}
output "rds_credentials_version_secret_string" {
  value = aws_secretsmanager_secret_version.rds_credentials_version.secret_string
}

output "google_client_credentials_version_arn" {
  value = aws_secretsmanager_secret_version.google_client_credential_version.arn
}

output "google_client_credentials_version_secret_string" {
  value = aws_secretsmanager_secret_version.google_client_credential_version.secret_string
}

output "dmk_api_credentials_version_arn" {
  value = aws_secretsmanager_secret_version.dmk_api_credential_version.arn
}

output "t_hp_sso_credentials_version_arn" {
  value = aws_secretsmanager_secret_version.t_hp_sso_credential_version.arn
}

output "t_hp_sso_credentials_version_secret_string" {
  value = aws_secretsmanager_secret_version.t_hp_sso_credential_version.secret_string
}

output "redis_auth_token_secret_arn" {
  description = "The ARN of the Redis auth token secret in Secrets Manager"
  value       = aws_secretsmanager_secret.redis_auth_token.arn
}

output "redis_auth_token_version_arn" {
  description = "The ARN of the Redis auth token secret version"
  value       = aws_secretsmanager_secret_version.redis_auth_token_version.arn
}

output "redis_auth_token_secret_string" {
  description = "The Redis auth token secret string"
  value       = aws_secretsmanager_secret_version.redis_auth_token_version.secret_string
  sensitive   = true
}