output "cluster_identifier" {
  description = "DBクラスター識別子"
  value = aws_rds_cluster.aurora_cluster.cluster_identifier
}

output "engine" {
  description = "DBエンジン"
  value = aws_rds_cluster.aurora_cluster.engine
}

output "engine_version" {
  description = "DBエンジンバージョン"
  value = aws_rds_cluster.aurora_cluster.engine_version
}

output "database_name" {
  description = "データベース名"
  value = aws_rds_cluster.aurora_cluster.database_name
}

output "db_instance_count" {
  description = "DBインスタンス数"
  value = length(aws_rds_cluster.aurora_cluster.*.id)
}

output "db_primary_instance_identifier" {
  value = aws_rds_cluster_instance.aurora_instance.identifier
}

# output "db_replica_instance_identifier" {
#   value = aws_rds_cluster_instance.replica_instance.identifier
# }

output "db_instance_class" {
  value = aws_rds_cluster_instance.aurora_instance[*].instance_class
}

