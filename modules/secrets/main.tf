# Secrets Managerでシークレットを作成し、KMSキーで暗号化
resource "aws_kms_key" "secrets" {
  description = "KMS key for secrets"
  deletion_window_in_days = 30
}
resource "aws_secretsmanager_secret" "rds_credentials" {
  name = var.environment == "staging" ? "${var.environment}-rds-credentials" : "${var.environment}-rds-credentials-v2"
  kms_key_id = aws_kms_key.secrets.arn
}

resource "aws_secretsmanager_secret_version" "rds_credentials_version" {
  secret_id     = aws_secretsmanager_secret.rds_credentials.id
  secret_string = jsonencode({
    dbname = var.db_name
    username = var.db_master_username
    password = var.db_master_password
    writer_host = var.db_writer_host
    reader_host = var.db_reader_host
  })
}

// google client情報
resource "aws_secretsmanager_secret" "google_client_credential" {
   name = var.environment == "staging" ? "${var.environment}-google-client-credential" : "${var.environment}-google-client-credential-v2"
   kms_key_id = aws_kms_key.secrets.arn
}

resource "aws_secretsmanager_secret_version" "google_client_credential_version" {
   secret_id     = aws_secretsmanager_secret.google_client_credential.id
   secret_string = jsonencode({
     client_id = var.google_client_id
     client_secret = var.google_client_secret
     google_auth = var.google_auth
     redirect_uri = var.google_redirect_uri
   })
}

resource "aws_secretsmanager_secret" "dmk_api_credential" {
  name = var.environment == "staging" ? "${var.environment}-dmk-api-credential" : "${var.environment}-dmk-api-credential-v2"
  kms_key_id = aws_kms_key.secrets.arn
}

resource "aws_secretsmanager_secret_version" "dmk_api_credential_version" {
  secret_id     = aws_secretsmanager_secret.dmk_api_credential.id
  secret_string = jsonencode({
    dmk_endpoint = var.dmk_endpoint
    dmk_api_user_id = var.dmk_api_user_id
    dmk_api_user_password = var.dmk_api_user_password
  })
}

// t-hp SSO用の秘密情報
resource "aws_secretsmanager_secret" "t_hp_sso_credential" {
  name = var.environment == "staging" ? "${var.environment}-t-hp-sso-credential" : "${var.environment}-t-hp-sso-credential-v2"
  kms_key_id = aws_kms_key.secrets.arn
}

resource "aws_secretsmanager_secret_version" "t_hp_sso_credential_version" {
  secret_id     = aws_secretsmanager_secret.t_hp_sso_credential.id
  secret_string = jsonencode({
    t_hp_sso_jwt_secret = var.t_hp_sso_jwt_secret
  })
}

// Redis auth token用の秘密情報
resource "aws_secretsmanager_secret" "redis_auth_token" {
  name = var.environment == "staging" ? "${var.environment}-redis-auth-token" : "${var.environment}-redis-auth-token-v2"
  kms_key_id = aws_kms_key.secrets.arn
}

resource "aws_secretsmanager_secret_version" "redis_auth_token_version" {
  secret_id     = aws_secretsmanager_secret.redis_auth_token.id
  secret_string = jsonencode({
    auth_token = var.redis_auth_token
  })
}