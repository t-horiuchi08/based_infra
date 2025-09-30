variable "environment" {
    type = string
}

variable "rds_credentials_arn" {
    type = string
}
variable "apply_immediately" {
    type = bool
}
variable "deletion_protection" {
    type = bool
}
# クラスタパラメータグループの作成
variable "db_cluster_parameter_group_name" {
  type = string
}

# インスタンスパラメータグループの作成
variable "db_instance_parameter_group_name" {
  type = string
}

variable "db_auto_minor_version_upgrade" {
  type = bool
}

# クラスタの識別子（クラスターID）
variable "db_cluster_identifier" {
    type = string
}

# クラスタのエンジン
variable "db_engine" {
    type = string
}
# クラスタのエンジンバージョン
variable "db_engine_version" {
    type = string
}

# データベース名
variable "db_name" {
    type = string
    sensitive = true
}

# マスターユーザー名
variable "db_master_username" {
    type = string
    sensitive = true
}

# マスターパスワード
variable "db_master_password" {
    type = string
    sensitive = true
}

# サブネットグループの名前
variable "db_subnet_group_name" {
    type = string
}

# サブネットグループのサブネットID
variable "db_security_group_id" {
  type        = list(string)
}

# インスタンスの数
variable "db_instance_count" {
  type        = number
}

variable "db_primary_instance_identifier" {
  type = string
}

variable "db_replica_instance_identifier" {
  type = string
}

variable "db_instance_class" {
  type = string
}

variable "db_monitoring_interval" {
    type = number
}

variable "db_promotion_tier" {
    type = number
}

variable "db_primary_instance_az" {
    type = string
}

variable "db_monitoring_role_arn" {
    type = string
}
variable "kms_key_id" {
    type = string
}
