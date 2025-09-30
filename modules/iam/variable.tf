variable "environment" {
  type = string
  description = "Environment"
}
variable "ecs_task_execution_name" {
  type = string
  description = "ECS Task Execution Role Name"
}
variable "ecs_task_name" {
  type = string
  description = "ECS Task Role Name"
}
variable "kms_decrypt_policy_name" {
  type        = string
  description = "KMS Decrypt Policy Name"
}

variable "batch_bucket_id" {
    type        = string
    description = "Batch Bucket ID"
}

variable "batch_bucket" {
    type        = string
    description = "Batch Bucket"
}

variable "redis_auth_token_secret_arn" {
    type        = string
    description = "Redis auth token secret ARN from Secrets Manager"
}