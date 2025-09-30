output "ecs_cluster_name" {
  value = aws_ecs_cluster.cluster.name
  description = "ECSクラスタ名"
}
output "ecs_cluster_arn" {
  value = aws_ecs_cluster.cluster.arn
  description = "ECSクラスタARN"
}
// ECSサービス詳細情報
output "ecs_service_name" {
  value = aws_ecs_service.app_service.name
  description = "ECSサービス名"
}
output "ecs_service_arn" {
  value = aws_ecs_service.app_service.id
  description = "ECSサービスARN"
}
output "task_definition_family" {
  value = aws_ecs_task_definition.app_task.family
  description = "タスク定義ファミリー"
}
output "task_definition_revision" {
  value = aws_ecs_task_definition.app_task.revision
  description = "タスク定義リビジョン"
}
output "ecs_subnet_ids" {
  value = aws_ecs_service.app_service.network_configuration[0].subnets
}
output "ecs_security_group_ids" {
  value = aws_ecs_service.app_service.network_configuration[0].security_groups
}
output "ecs_task_definition_batch_arn" {
  value = aws_ecs_task_definition.batch_task.arn
}