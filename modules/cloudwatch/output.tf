output "log_group_arns" {
  description = "ARNs of the CloudWatch Log Groups"
  value       = aws_cloudwatch_log_group.ecs_log_group[*].arn
}

output "queue_worker_log_group_name" {
  description = "Name of the queue worker log group"
  value       = "/ecs/${var.environment}-queue-worker-logs"
}

output "t_pocket_queue_worker_log_group_name" {
  description = "Name of the t-pocket queue worker log group"
  value       = "/ecs/${var.environment}-t-pocket-queue-worker-logs"
}
