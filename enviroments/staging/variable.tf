variable "environment" {}
variable "aws_region" {}
variable "region" {}
variable "vpc_id" {}
variable "vpc_cidr" {}
variable "vpc_name" {}
variable "public_subnet_ids" {}
variable "public_subnet_names" {}
variable "public_route_table_ids" {}
variable "public_route_table_names" {}
variable "igw_id" {}
variable "igw_name" {}
variable "public_subnet_cidrs" {}
variable "public_subnet_azs" {}
variable "public_subnet_map_public_ip_on_launch" {}
variable "private_subnet_cidrs" {}
variable "private_route_table_names" {}
// セキュリティグループ
variable "alb_name" {}
variable "ecs_app_sg_name" {}
variable "ecs_batch_sg_name" {}
variable "batch_security_group_ingress_cidrs" {}
variable "rds_name" {}
variable "ecs_container_port__nginx" {}
variable "ecs_container_port__php" {}
// route53
variable "domain_name" {}
variable "t_sample_domain_name" {}
/**
t-pocket対応
*/
variable "t_pocket_domain_name" {}
// acm
variable "is_overwrite" {}
// secrets manager
variable "db_name" {}
variable "db_master_username" {}
variable "db_master_password" {}
variable "db_writer_host" {}
variable "db_reader_host" {}
variable "google_client_id" {}
variable "google_client_secret" {}
variable "google_auth" {}
variable "google_redirect_uri" {}
variable "t_hp_sso_jwt_secret" {}
// RDS
variable "apply_immediately" {}
variable "deletion_protection" {}
variable "db_cluster_parameter_group_name" {}
variable "db_instance_parameter_group_name" {}
variable "db_auto_minor_version_upgrade" {}
variable "db_cluster_identifier" {}
variable "db_engine" {}
variable "db_engine_version" {}
variable "db_subnet_group_name" {}
variable "db_existing_security_group" {}
variable "db_instance_count" {}
variable "db_primary_instance_identifier" {}
variable "db_replica_instance_identifier" {}
variable "db_instance_class" {}
variable "db_monitoring_interval"{}
variable "db_promotion_tier" {}
variable "db_monitoring_role_arn" {}
variable "db_primary_instance_az" {}
variable "kms_key_id" {}
// ALB
variable "ecs_app_alb_name" {}
variable "app_name" {}
variable "t_pocket_app_name" {}
# 7/13_追加
variable "ecs_batch_nlb_name" {}
variable "enable_deletion_protection" {}
// IAM
variable "kms_decrypt_policy_name" {}
// ECR
variable "ecr_repo_name" {}
variable "t_pocket_ecr_repo_name" {}
// ECS
variable "ecs_task_execution_name" {
  type = string
}
variable "ecs_task_name" {
  type = string
}

variable "ecs_cluster_name" {}
variable "ecs_task_family" {}
variable "ecs_container_port__php_build" {}
variable "ecs_container_port__php_fpm" {}
variable "ecs_service_launch_type" {}
// App用
variable "ecs_container_cpu__app" {}
variable "ecs_container_memory__app" {}
variable "ecs_container_name__app_nginx" {}
variable "ecs_container_tag__app_nginx" {}
variable "ecs_container_name__app_php" {}
variable "ecs_container_tag__app_php" {}
variable "ecs_service_name__app" {}
variable "ecs_service_desired_count__app" {}
// batch用
variable "ecs_container_cpu__batch" {}
variable "ecs_container_memory__batch" {}
variable "ecs_container_name__batch_nginx"{}
variable "ecs_container_tag__batch_nginx" {}
variable "ecs_container_name__batch_php" {}
variable "ecs_container_tag__batch_php" {}
variable "ecs_service_name__batch" {}
variable "ecs_service_desired_count__batch" {}

variable "namespace_id" {}

variable "server_name" {}
variable "session_domain" {}
variable "customer_domain" {}
variable "customer_api_domain" {}
variable "admin_domain" {}
variable "admin_api_domain" {}
variable "app_debug" {}
variable "app_url" {}
variable "upstream_host" {}
variable "broadcast_driver" {}
variable "cache_driver" {}
variable "queue_connection" {}
variable "session_driver" {}
variable "session_lifetime" {}
variable "session_cookie" {}
variable "session_secure_cookie" {}
variable "redis_host" {}
variable "redis_password" {}
variable "redis_port" {}
variable "mail_driver" {}
variable "mail_mailer" {}
variable "mail_host" {}
variable "mail_port" {}
variable "mail_username" {}
variable "mail_password" {}
variable "mail_encryption" {}
variable "mail_from_address" {}
variable "mail_from_name" {}
variable "image_tag" {}
variable "dmk_endpoint" {}
variable "dmk_api_user_id" {}
variable "dmk_api_user_password" {}
variable "public_key" {}
variable "nlb_eip_az_c_id" {}
variable "sample_shipping_list_destination_mail_to_address" {}
variable "stock_shipment_quantity_list_destination_mail_to_address" {}
variable "kenall_api_key" {}
variable "send_orders_to_dmk_chat_url" {}
variable "merge_notification_space_url" {}
variable "cognito_domain" {}
variable "cognito_client_id" {}
variable "cognito_client_secret" {}
variable "cognito_user_pool_id" {}
variable "cognito_jwks_url" {}
variable "ecs_service_name__t_pocket_app" {}
variable "ecs_service_desired_count__t_pocket" {}
variable "t_pocket_app_url" {}
variable "sqs_queue_prefix" {}
# cognito
variable "access_token_validity_minutes" {}
variable "id_token_validity_minutes" {}
variable "refresh_token_validity_days" {}
variable "user_pool_name" {}
variable "client_name" {}
variable "domain_prefix" {}
variable "mfa_configuration" {}
variable "password_minimum_length" {}
variable "password_require_lowercase" {}
variable "password_require_numbers" {}
variable "password_require_symbols" {}
variable "password_require_uppercase" {}
variable "cognito_redirect_url" {}
variable "t_pocket_redirect_url" {}


variable "t_pocket_image_tag" {}
variable "ecs_container_name__t_pocket_php" {}
variable "ecs_container_name__t_pocket_nginx" {}
variable "t_pocket_namespace_id" {}

variable "aws_bucket_photo_share" {}
// SQS
# variable "account_id" {}
# variable "private_subnets" {}
# variable "aws_sqs_queue_name" {}
# variable "aws_sqs_dead_letter_queue_name" {}
# variable "aws_sqs_access_policy_name" {}
// t-hp用
variable "t_hp_domain_name" {}
variable "deploy_flg" {
  type = bool
  default = false
}
variable "t_hp_image_tag" {
  type    = string
  default = "latest"
}
variable "ecs_container_cpu__t_hp_admin_app" {}
variable "ecs_container_memory__t_hp_admin_app" {}
variable "t_hp_admin_server_name" {}
variable "t_hp_customer_domain" {}
variable "t_hp_customer_redirect_url" {}
variable "t_hp_admin_domain" {}
variable "t_hp_admin_redirect_url" {}
variable "t_hp_front_server_name" {}
variable "t_hp_admin_url" {}
variable "t_hp_front_url" {}
variable "t_hp_session_domain" {}
variable "ecs_service_desired_count__t_hp_front_app" {}
variable "ecs_service_desired_count__t_hp_admin_app" {}
variable "ecs_container_cpu__t_hp_front_app" {}
variable "ecs_container_memory__t_hp_front_app" {}

variable "t_hp_app_name" {}

variable "enable_https" {
  type = bool
  default = false
}

variable "t_hp_mail_from_address" {}
variable "t_sample_site_url" {}
variable "t_hp_site_url" {}

# ElastiCache Redis設定
variable "redis_node_type" {
  description = "ElastiCache Redis node type"
  type        = string
  default     = "cache.t3.small"
}

variable "redis_num_cache_clusters" {
  description = "Number of cache clusters (nodes) in the replication group"
  type        = number
  default     = 1
}

variable "redis_snapshot_retention_limit" {
  description = "Number of days to retain automatic snapshots"
  type        = number
  default     = 7
}

variable "redis_snapshot_window" {
  description = "Daily time range for automatic snapshots (UTC)"
  type        = string
  default     = "12:00-14:00"
}

variable "redis_maintenance_window" {
  description = "Weekly time range for maintenance (UTC)"
  type        = string
  default     = "fri:17:00-fri:18:00"
}

variable "redis_automatic_failover_enabled" {
  description = "Enable automatic failover"
  type        = bool
  default     = false
}

variable "redis_multi_az_enabled" {
  description = "Enable Multi-AZ deployment"
  type        = bool
  default     = false
}

variable "redis_log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 14
}

variable "redis_alarm_actions" {
  description = "List of ARNs to notify when alarm triggers"
  type        = list(string)
  default     = []
}

variable "redis_auth_token" {
  description = "Auth token for Redis cluster"
  type        = string
  sensitive   = true
}

variable "t_hp_cache_driver" {
  description = "T-HP Cache Driver"
  type        = string
}
