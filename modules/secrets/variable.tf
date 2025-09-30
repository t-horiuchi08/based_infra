variable "environment" {
  type        = string
  description = "The environment (staging or production)"
}

variable "db_name" {
  type        = string
  sensitive   = true
  description = "The name of the RDS database"
}

variable "db_master_username" {
  type        = string
  sensitive   = true
  description = "The master username for the RDS instance"
}

variable "db_master_password" {
  type        = string
  sensitive   = true
  description = "The master password for the RDS instance"
}

variable "db_writer_host" {
  type        = string
  sensitive   = true
  description = "The host of the RDS database"
}
variable "db_reader_host" {
    type        = string
  sensitive   = true
    description = "The host of the RDS database"
}

variable "google_client_id" {
   type        = string
  sensitive   = true
   description = "The client id of the google client"
}
variable "google_client_secret" {
   type        = string
   sensitive   = true
   description = "The client secret of the google client"
}
variable "google_auth" {
    type        = string
    sensitive   = true
    description = "The auth of the google client"
}
variable "google_redirect_uri" {
    type        = string
  sensitive   = true
    description = "The redirect uri of the google client"
}
variable "dmk_endpoint" {
  type        = string
  sensitive   = true
  description = "The endpoint of the dmk api"
}
variable "dmk_api_user_id" {
  type        = string
  sensitive   = true
  description = "The user id of the dmk api"
}
variable "dmk_api_user_password" {
  type        = string
  sensitive   = true
  description = "The user password of the dmk api"
}
variable "t_hp_sso_jwt_secret" {
  type        = string
  sensitive   = true
  description = "The jwt secret of the t-hp sso"
}

variable "redis_auth_token" {
  type        = string
  sensitive   = true
  description = "The auth token for Redis ElastiCache cluster"
}