variable "environment" {
  type        = string
  description = "環境名 (staging, production)"
}

variable "region" {
  type        = string
  description = "AWSリージョン"
}

variable "user_pool_name" {
  type        = string
  description = "Cognitoユーザープールの名前"
}

variable "client_name" {
  type        = string
  description = "Cognitoアプリクライアントの名前"
}

variable "domain_prefix" {
  type        = string
  description = "Cognitoドメインのプレフィックス"
}

variable "mfa_configuration" {
  type        = string
  description = "MFA構成 (OFF, OPTIONAL, REQUIRED)"
  default     = "OFF"
}

variable "password_minimum_length" {
  type        = number
  description = "パスワードの最小長"
  default     = 8
}

variable "password_require_lowercase" {
  type        = bool
  description = "パスワードに小文字を要求するか"
  default     = true
}

variable "password_require_numbers" {
  type        = bool
  description = "パスワードに数字を要求するか"
  default     = true
}

variable "password_require_symbols" {
  type        = bool
  description = "パスワードに記号を要求するか"
  default     = true
}

variable "password_require_uppercase" {
  type        = bool
  description = "パスワードに大文字を要求するか"
  default     = true
}

variable "google_client_id" {
  type        = string
  description = "GoogleのクライアントID"
  sensitive   = true
}

variable "google_client_secret" {
  type        = string
  description = "Googleのクライアントシークレット"
  sensitive   = true
}

variable "callback_urls" {
  type        = list(string)
  description = "コールバックURL一覧"
}

variable "logout_urls" {
  type        = list(string)
  description = "ログアウトURL一覧"
}

variable "access_token_validity_minutes" {
  type        = number
  description = "アクセストークンの有効期間（分）"
  default     = 1440  # 24時間 (1日)
}

variable "id_token_validity_minutes" {
  type        = number
  description = "IDトークンの有効期間（分）"
  default     = 1440  # 24時間 (1日)
}

variable "refresh_token_validity_days" {
  type        = number
  description = "リフレッシュトークンの有効期間（日）"
  default     = 1  # 1日
}
