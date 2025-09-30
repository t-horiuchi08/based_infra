data "aws_secretsmanager_secret_version" "rds_credentials_version" {
  secret_id = var.rds_credentials_arn
}
locals {
  rds_credentials = jsondecode(data.aws_secretsmanager_secret_version.rds_credentials_version.secret_string)
}
# Auroraクラスターの定義
resource "aws_rds_cluster" "aurora_cluster" {
    deletion_protection = var.deletion_protection
    apply_immediately = var.apply_immediately #クラスターの変更を即時適用するかどうか
    cluster_identifier = var.db_cluster_identifier #クラスターID
    engine = var.db_engine #エンジン
    # engine_version = var.db_engine_version #エンジンバージョン
    database_name = var.db_name #データベース名
    master_username = local.rds_credentials["username"] #マスターユーザー名
    master_password = local.rds_credentials["password"] #マスターパスワード
    db_cluster_parameter_group_name = var.db_cluster_parameter_group_name #クラスターパラメータグループ
    db_subnet_group_name = var.db_subnet_group_name #サブネットグループ
    vpc_security_group_ids = var.db_security_group_id #セキュリティグループ
    skip_final_snapshot = true
    kms_key_id = var.kms_key_id
    tags = {
        Name = var.db_cluster_identifier
    }
}

# Auroraインスタンスの定義
resource "aws_rds_cluster_instance" "aurora_instance" {
  identifier = var.db_primary_instance_identifier #インスタンスID
  availability_zone = var.db_primary_instance_az #アベイラビリティゾーン
  cluster_identifier = aws_rds_cluster.aurora_cluster.id #クラスターID
  instance_class = var.db_instance_class #インスタンスクラス
  engine = aws_rds_cluster.aurora_cluster.engine #エンジン
  # engine_version = aws_rds_cluster.aurora_cluster.engine_version #エンジンバージョン
  db_parameter_group_name = var.db_instance_parameter_group_name #インスタンスパラメータグループ
  auto_minor_version_upgrade = var.db_auto_minor_version_upgrade #マイナーバージョンの自動アップグレード
  monitoring_interval = var.db_monitoring_interval #監視間隔
  promotion_tier = var.db_promotion_tier #インスタンスのフェイルオーバー優先度設定
  monitoring_role_arn = var.db_monitoring_role_arn #モニタリングロールARN
  tags = {
    Name = var.db_primary_instance_identifier
  }
}

resource "aws_rds_cluster_instance" "replica_instance" {
  count = var.environment == "production" ? 1 : 0
  identifier = var.db_replica_instance_identifier #インスタンスID
  cluster_identifier = aws_rds_cluster.aurora_cluster.id #クラスターID
  instance_class = var.db_instance_class #インスタンスクラス
  engine = aws_rds_cluster.aurora_cluster.engine #エンジン
  # engine_version = aws_rds_cluster.aurora_cluster.engine_version #エンジンバージョン
  db_parameter_group_name = var.db_instance_parameter_group_name #インスタンスパラメータグループ
  auto_minor_version_upgrade = var.db_auto_minor_version_upgrade #マイナーバージョンの自動アップグレード
  monitoring_interval = var.db_monitoring_interval #監視間隔
  promotion_tier = var.db_promotion_tier #インスタンスのフェイルオーバー優先度設定
  monitoring_role_arn = var.db_monitoring_role_arn #モニタリングロールARN

  tags = {
    Name = var.db_replica_instance_identifier
  }
}
