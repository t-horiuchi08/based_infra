variable "environment" {
  type = string
  description = "Environment"
}
variable "ecs_cluster_arn" {
  type = string
  description = "ECS Cluster ARN"
}
variable "eventbridge_ecs_role_arn" {
  type = string
  description = "EventBridge ECS Role ARN"
}
variable "ecs_app_task_definition_arn" {
  type = string
  description = "ECS App Task Definition ARN"
}
variable "private_subnet_ids" {
  type = list(string)
  description = "Private Subnet IDs"
}
variable "service_security_group__batch" {
  type = string
  description = "Service Security Group"
}
variable "ecs_container_name__batch_php" {
  type = string
  description = "ECS Container Name"
}