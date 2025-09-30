// CloudWatchロググループの作成
resource "aws_cloudwatch_log_group" "ecs_log_group" {
  count = length(local.log_groups)
  name  = local.log_groups[count.index]

  retention_in_days = 90

  tags = {
    Name = "${var.environment}-ecs-log-group-${count.index}"
  }
}

// ロググループのリスト
locals {
  log_groups = [
    "/ecs/${var.environment}-${var.ecs_cluster_name}-app-nginx-logs",
    "/ecs/${var.environment}-${var.ecs_cluster_name}-app-php-logs",
    "/ecs/${var.environment}-${var.ecs_cluster_name}-batch-nginx-logs",
    "/ecs/${var.environment}-${var.ecs_cluster_name}-batch-php-logs",
    "/ecs/${var.environment}-${var.ecs_cluster_name}-t-pocket-php-logs",
    "/ecs/${var.environment}-${var.ecs_cluster_name}-t-pocket-nginx-logs",
    "/ecs/${var.environment}-queue-worker-logs",
    "/ecs/${var.environment}-t-pocket-queue-worker-logs",
    "/ecs/${var.environment}-t-hp-admin-php-logs",
    "/ecs/${var.environment}-t-hp-admin-nginx-logs",
    "/ecs/${var.environment}-t-hp-front-php-logs",
    "/ecs/${var.environment}-t-hp-front-nginx-logs"
  ]
}