# ElastiCache Subnet Group
resource "aws_elasticache_subnet_group" "redis_subnet_group" {
  name       = "${var.environment}-redis-subnet-group"
  subnet_ids = var.private_subnet_ids
  
  tags = {
    Name        = "${var.environment}-redis-subnet-group"
    Environment = var.environment
  }
}

# ElastiCache Redis Cluster
resource "aws_elasticache_replication_group" "redis" {
  replication_group_id         = "${var.environment}-t-hp-redis"
  description                  = "Redis cluster for t-hp service bitmap facet search"
  
  # ノード設定
  node_type                    = var.node_type
  port                         = 6379
  parameter_group_name         = "default.redis7"
  
  # レプリケーション設定
  num_cache_clusters           = var.num_cache_clusters
  
  # ネットワーク設定
  subnet_group_name            = aws_elasticache_subnet_group.redis_subnet_group.name
  security_group_ids           = [var.redis_security_group_id]
  
  # セキュリティ設定
  at_rest_encryption_enabled   = true
  transit_encryption_enabled   = true
  auth_token                   = jsondecode(var.redis_auth_token_secret_string)["auth_token"]
  
  # バックアップ設定
  snapshot_retention_limit     = var.snapshot_retention_limit
  snapshot_window              = var.snapshot_window
  
  # メンテナンス設定
  maintenance_window           = var.maintenance_window
  
  # 自動フェイルオーバー
  automatic_failover_enabled   = var.automatic_failover_enabled
  multi_az_enabled            = var.multi_az_enabled
  
  # ログ設定
  log_delivery_configuration {
    destination      = aws_cloudwatch_log_group.redis_slow_log.name
    destination_type = "cloudwatch-logs"
    log_format       = "text"
    log_type         = "slow-log"
  }
  
  tags = {
    Name        = "${var.environment}-t-hp-redis"
    Environment = var.environment
    Service     = "t-hp"
    Purpose     = "bitmap-facet-search"
  }
}

# CloudWatch Log Group for Redis slow logs
resource "aws_cloudwatch_log_group" "redis_slow_log" {
  name              = "/aws/elasticache/redis/${var.environment}-t-hp-redis/slow-log"
  retention_in_days = var.log_retention_days
  
  tags = {
    Name        = "${var.environment}-redis-slow-log"
    Environment = var.environment
    Service     = "t-hp"
  }
}

# CloudWatch Alarms for Redis monitoring
resource "aws_cloudwatch_metric_alarm" "redis_cpu_utilization" {
  alarm_name          = "${var.environment}-redis-cpu-utilization"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ElastiCache"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "This metric monitors redis cpu utilization"
  alarm_actions       = var.alarm_actions
  
  dimensions = {
    CacheClusterId = "${aws_elasticache_replication_group.redis.replication_group_id}-001"
  }
  
  tags = {
    Name        = "${var.environment}-redis-cpu-alarm"
    Environment = var.environment
  }
}

resource "aws_cloudwatch_metric_alarm" "redis_memory_utilization" {
  alarm_name          = "${var.environment}-redis-memory-utilization"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "DatabaseMemoryUsagePercentage"
  namespace           = "AWS/ElastiCache"
  period              = "300"
  statistic           = "Average"
  threshold           = "85"
  alarm_description   = "This metric monitors redis memory utilization"
  alarm_actions       = var.alarm_actions
  
  dimensions = {
    CacheClusterId = "${aws_elasticache_replication_group.redis.replication_group_id}-001"
  }
  
  tags = {
    Name        = "${var.environment}-redis-memory-alarm"
    Environment = var.environment
  }
}
