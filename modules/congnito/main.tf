resource "aws_cognito_user_pool" "main" {
  name = "${var.environment}-${var.user_pool_name}"

  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]
  mfa_configuration        = var.mfa_configuration

  # メール設定
  email_configuration {
    email_sending_account = "COGNITO_DEFAULT"
  }

  # パスワードポリシー
  password_policy {
    minimum_length    = var.password_minimum_length
    require_lowercase = var.password_require_lowercase
    require_numbers   = var.password_require_numbers
    require_symbols   = var.password_require_symbols
    require_uppercase = var.password_require_uppercase
    temporary_password_validity_days = 7
  }

  schema {
    name                = "email"
    attribute_data_type = "String"
    mutable             = true
    required            = true
  }

  schema {
    name                = "name"
    attribute_data_type = "String"
    mutable             = true
    required            = true
  }

  # ユーザー属性の保持設定
  user_attribute_update_settings {
    attributes_require_verification_before_update = ["email"]
  }

  # アカウント復旧設定
  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  tags = {
    Name        = "${var.environment}-${var.user_pool_name}"
    Environment = var.environment
  }

  # 不要な差分を無視する
  lifecycle {
    ignore_changes = [
      password_policy[0].temporary_password_validity_days
    ]
  }
}

# Google IDプロバイダーの設定
resource "aws_cognito_identity_provider" "google" {
  user_pool_id  = aws_cognito_user_pool.main.id
  provider_name = "Google"
  provider_type = "Google"

  provider_details = {
    authorize_scopes = "email profile openid"
    client_id        = var.google_client_id
    client_secret    = var.google_client_secret
    attributes_url   = "https://people.googleapis.com/v1/people/me?personFields="
    attributes_url_add_attributes = "true"
    authorize_url    = "https://accounts.google.com/o/oauth2/v2/auth"
    oidc_issuer      = "https://accounts.google.com"
    token_request_method = "POST"
    token_url        = "https://www.googleapis.com/oauth2/v4/token"
  }

  attribute_mapping = {
    email    = "email"
    username = "sub"
    name     = "name"
  }

  # 不要な差分を無視する
  lifecycle {
    ignore_changes = [
      provider_details
    ]
  }
}

# アプリケーションクライアントの設定
resource "aws_cognito_user_pool_client" "client" {
  name                                 = "${var.environment}-${var.client_name}"
  user_pool_id                         = aws_cognito_user_pool.main.id
  generate_secret                      = true
  allowed_oauth_flows                  = ["code", "implicit"]
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_scopes                 = ["email", "openid", "profile"]
  callback_urls                        = var.callback_urls
  logout_urls                          = var.logout_urls
  supported_identity_providers         = ["Google"]

  # トークン設定
  token_validity_units {
    access_token  = "minutes"
    id_token      = "minutes"
    refresh_token = "days"
  }

  access_token_validity  = var.access_token_validity_minutes
  id_token_validity      = var.id_token_validity_minutes
  refresh_token_validity = var.refresh_token_validity_days

  prevent_user_existence_errors = "ENABLED"
}

# ユーザープールドメインの設定
resource "aws_cognito_user_pool_domain" "main" {
  domain       = "${var.environment}-${var.domain_prefix}"
  user_pool_id = aws_cognito_user_pool.main.id
}
