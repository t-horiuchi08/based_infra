// 共通
variable "environment" {
    type = string
    description = "Environment"
}
variable "ecs_app_alb_name" {
    type = string
    description = "ECS app alb name"

}
variable "region" {
    type = string
    description = "AWS region"
}
variable "ecs_cluster_name" {
  type = string
  description = "ECS cluster name"
}
variable "ecs_task_family" {
    type = string
    description = "ECS task family"
}
variable "ecs_container_port__nginx" {
    type = string
    description = "ECS container port"
}
variable "ecs_container_port__php_build" {
    type = string
    description = "ECS container port"
}
variable "ecs_container_port__php_fpm" {
    type = string
    description = "ECS container port"

}
variable "ecs_service_launch_type" {
    type = string
    description = "ECS service launch type"
}
// App用
variable "ecs_container_cpu__app" {
    type = string
    description = "ECS container cpu"
}
variable "ecs_container_memory__app" {
    type = string
    description = "ECS container memory"
}
variable "ecs_task_execution_role_arn" {
    type = string
    description = "ECS task execution role arn"
}
variable "ecs_container_name__app_nginx" {
    type = string
    description = "ECS container name"
}
variable "app_nginx_repository_url" {
    type = string
    description = "ECS container image"
}
variable "ecs_container_tag__app_nginx" {
    type = string
    description = "ECS container tag"

}
variable "ecs_container_name__app_php" {
    type = string
    description = "ECS container name"
}
variable "app_php_repository_url" {
    type = string
    description = "ECS container image"
}
variable "ecs_container_tag__app_php" {
    type = string
    description = "ECS container tag"
}
variable "ecs_task_role_arn" {
    type = string
    description = "ECS task role arn"
}
variable "ecs_service_name__app" {
    type = string
    description = "ECS service name"
}
variable "ecs_service_desired_count__app" {
    type = string
    description = "ECS service desired count"
}
variable "private_subnet_ids" {
    type = list(string)
    description = "Private subnets"
}
variable "service_security_group__app" {
    type = string
    description = "Service security group"
}
variable "alb_target_group_arn" {
    type = string
    description = "ALB target group arn"
}
// batch用
variable "ecs_container_cpu__batch" {
    type = string
    description = "ECS container cpu"
}
variable "ecs_container_memory__batch" {
    type = string
    description = "ECS container memory"
}
variable "ecs_container_name__batch_nginx" {
    type = string
    description = "ECS container name"
}
variable "batch_nginx_repository_url" {
    type = string
    description = "ECS container image"
}
variable "ecs_container_tag__batch_nginx" {
    type = string
    description = "ECS container tag"
}
variable "ecs_container_name__batch_php" {
    type = string
    description = "ECS container name"
}
variable "batch_php_repository_url" {
    type = string
    description = "ECS container image"
}
variable "ecs_container_tag__batch_php" {
type = string
    description = "ECS container tag"
}
variable "ecs_service_name__batch" {
    type = string
    description = "ECS service name"
}
variable "ecs_service_desired_count__batch" {
    type = string
    description = "ECS service desired count"
}
variable "public_subnet_ids" {
    type = list(string)
    description = "Public subnets"
}
variable "service_security_group__batch" {
    type = string
    description = "Service security group"
}
variable "rds_credentials_arn" {
    type = string
    description = "RDS credentials arn"
}
variable "app_name" {
    type = string
    description = "App name"
}
variable "namespace_id" {
    type = string
    description = "Namespace id"
}

variable "server_name" {
    type = string
    description = "Server name"

}
variable "session_domain" {
    type = string
    description = "Session domain"

}
variable "customer_domain" {
    type = string
    description = "Customer domain"

}
variable "customer_api_domain" {
    type = string
    description = "Customer api domain"
}
variable "admin_domain" {
    type = string
    description = "Admin domain"
}
variable "admin_api_domain" {
    type = string
    description = "Admin api domain"
}
variable "app_debug" {
    type = string
    description = "App debug"
}
variable "app_url" {
    type = string
    description = "App url"
}
variable "upstream_host" {
    type = string
    description = "upstream_host"
}
variable "google_client_credential_arn" {
    type = string
    description = "Google client credential arn"
}
variable "broadcast_driver" {
    type = string
    description = "BROADCAST_DRIVER"
}
variable "cache_driver" {
    type = string
    description = "CACHE_DRIVER"
}
variable "queue_connection" {
    type = string
    description = "QUEUE_CONNECTION"
}
variable "session_driver" {
    type = string
    description = "SESSION_DRIVER"
}
variable "session_lifetime" {
    type = string
    description = "SESSION_LIFETIME"
}
variable "session_cookie" {
    type = string
    description = "SESSION_COOKIE"

}
variable "session_secure_cookie" {
    type = string
    description = "SESSION_SECURE_COOKIE"
}
variable "redis_host" {
    type = string
    description = "REDIS_HOST"
}
variable "redis_password" {
    type = string
    description = "REDIS_PASSWORD"
}
variable "redis_port" {
    type = string
    description = "REDIS_PORT"
}
variable "mail_driver" {
    type = string
    description = "MAIL_DRIVER"
}
variable "mail_mailer" {
    type = string
    description = "MAIL_MAILER"
}
variable "mail_host" {
    type = string
    description = "MAIL_HOST"
}
variable "mail_port" {
    type = string
    description = "MAIL_PORT"
}
variable "mail_username" {
    type = string
    sensitive = true
    description = "MAIL_USERNAME"
}
variable "mail_password" {
    type = string
    sensitive = true
    description = "MAIL_PASSWORD"
}
variable "mail_encryption" {
    type = string
    description = "MAIL_ENCRYPTION"
}
variable "mail_from_address" {
    type = string
    description = "MAIL_FROM_ADDRESS"
}
variable "mail_from_name" {
    type = string
    description = "mail_from_name"
}
variable "image_tag" {
    type = string
    description = "image tag"
}
variable "dmk_api_credentials_version_arn" {
    type        = string
    description = "The ARN of the DMK API credentials secret in Secrets Manager"
}

variable "batch_bucket_name" {
    type        = string
    description = "Batch Bucket Name"
}

variable "stock_shipment_quantity_list_destination_mail_to_address" {
    type        = string
    description = "Stock Shipment Quantity List Destination Mail To Address"
}
variable "sample_shipping_list_destination_mail_to_address" {
    type        = string
    description = "Sample Shipping List Destination Mail To Address"
}
variable "kenall_api_key" {
    type        = string
    description = "Kenall API Key"
    sensitive = true
}
variable "send_orders_to_dmk_chat_url" {
    type        = string
    description = "Send Orders To DMK Chat URL"
}
variable "cognito_domain" {
    type        = string
    description = "Cognito Domain"
}
variable "cognito_client_id" {
    type        = string
    description = "Cognito Client ID"
}
variable "cognito_client_secret" {
    type        = string
    description = "Cognito Client Secret"
}
variable "cognito_user_pool_id" {
    type        = string
    description = "Cognito User Pool ID"
}
variable "cognito_jwks_url" {
    type        = string
    description = "Cognito JWKS URL"
}

// t-pocket用の変数追加
variable "ecs_container_name__t_pocket_php" {
  description = "T-Pocket PHPコンテナ名"
  type        = string
}

variable "ecs_container_name__t_pocket_nginx" {
  description = "T-Pocket Nginxコンテナ名"
  type        = string
}

variable "t_pocket_php_repository_url" {
  description = "T-Pocket PHPリポジトリURL"
  type        = string
}

variable "t_pocket_nginx_repository_url" {
  description = "T-Pocket NginxリポジトリURL"
  type        = string
}



variable "t_pocket_image_tag" {
  description = "T-Pocket イメージタグ"
  type        = string
  default     = ""
}

variable "ecs_service_name__t_pocket_app" {
  description = "T-Pocket ECSサービス名"
  type        = string
  default     = ""
}

variable "ecs_service_desired_count__t_pocket" {
  description = "T-Pocket ECSサービスのデザイアカウント"
  type        = number
  default     = 1
}

variable "t_pocket_server_name" {
  description = "T-Pocket サーバー名"
  type        = string
  default     = ""
}

variable "t_pocket_app_url" {
  description = "T-Pocket アプリケーションURL"
  type        = string
  default     = ""
}

variable "t_pocket_session_domain" {
  description = "T-Pocket セッションドメイン"
  type        = string
  default     = ""
} 

variable "t_pocket_namespace_id" {
  description = "T-Pocket 名前空間ID"
  type        = string
  default     = ""
}

variable "t_pocket_target_group_arn" {
  description = "T-Pocket用のターゲットグループARN"
  type        = string
  default     = ""
}

# SQS関連の変数
variable "aws_sqs_queue_name" {
  description = "t-sampleアプリケーション用のSQSキュー名"
  type        = string
  default     = "staging-app-queue"
}

variable "sqs_queue_prefix" {
  description = "SQSキューのプレフィックス"
  type        = string
}

variable "sqs_dead_letter_queue_url" {
  description = "t-sampleアプリケーション用のデッドレターキューURL"
  type        = string
  default     = ""
}

variable "t_pocket_aws_sqs_queue_name" {
  description = "t-pocketアプリケーション用のSQSキュー名"
  type        = string
  default     = "staging-t-pocket-queue"
}

variable "t_pocket_sqs_queue_url" {
  description = "t-pocketアプリケーション用のSQSキューURL"
  type        = string
  default     = ""
}

variable "t_pocket_sqs_dead_letter_queue_url" {
  description = "t-pocketアプリケーション用のデッドレターキューURL"
  type        = string
  default     = ""
}
variable "merge_notification_space_url" {
  description = "Merge Notification Space URL"
  type        = string
}

variable "aws_bucket_photo_share" {
  description = "AWS S3バケット（写真共有用）"
  type        = string
}

/**
hp対応
*/
variable "ecs_container_cpu__t_hp_admin_app" {
  description = "T-HP App用のECSコンテナCPU"
  type        = string
  default     = "256"
}
variable "ecs_container_memory__t_hp_admin_app" {
  description = "T-HP App用のECSコンテナメモリ"
  type        = string
  default     = "512"
}
variable "ecs_container_cpu__t_hp_front_app" {
  description = "T-HP Front App用のECSコンテナCPU"
  type        = string
  default     = "256"
}
variable "ecs_container_memory__t_hp_front_app" {
  description = "T-HP Front App用のECSコンテナメモリ"
  type        = string
  default     = "512"
}
variable "ecs_service_desired_count__t_hp_admin_app" {
  description = "T-HP Admin App用のECSサービスのデザイアカウント"
  type        = number
  default     = 1
}
variable "ecs_service_desired_count__t_hp_front_app" {
  description = "T-HP Front App用のECSサービスのデザイアカウント"
  type        = number
  default     = 1
}
variable "service_security_group__t_hp_admin_app" {
  description = "T-HP Admin App用のサービスセキュリティグループ"
  type        = string
  default     = ""
}
variable "service_security_group__t_hp_front_app" {
  description = "T-HP Front App用のサービスセキュリティグループ"
  type        = string
  default     = ""
}
variable "t_hp_admin_target_group_arn" {
  description = "T-HP Admin用のターゲットグループARN"
  type        = string
  default     = ""
}
variable "t_hp_front_target_group_arn" {
  description = "T-HP Front用のターゲットグループARN"
  type        = string
  default     = ""
}
variable "cloudmap_my_t_hp_app_service_arn" {
  description = "T-HP App用のCloudMapサービスARN"
  type        = string
  default     = ""
}
variable "t_hp_admin_http_listener_arn" {
  description = "T-HP Admin用のHTTPリスナーARN"
  type        = string
  default     = ""
}
variable "t_hp_admin_https_listener_arn" {
  description = "T-HP Admin用のHTTPSリスナーARN"
  type        = string
  default     = ""
}
variable "t_hp_front_http_listener_arn" {
  description = "T-HP Front用のHTTPリスナーARN"
  type        = string
  default     = ""
}
variable "t_hp_front_https_listener_arn" {
  description = "T-HP Front用のHTTPSリスナーARN"
  type        = string
  default     = ""
}
variable "t_hp_sso_credentials_version_arn" {
  description = "T-HP SSO用の秘密情報のARN"
  type        = string
  default     = ""
}

variable "t_hp_app_php_repository_url" {
  description = "HP App PHP用のECRリポジトリURL"
  type        = string
  default     = ""
}
variable "t_hp_app_nginx_repository_url" {
  description = "HP App Nginx用のECRリポジトリURL"
  type        = string
  default     = ""
}
variable "t_hp_image_tag" {
  description = "HP App用のイメージタグ"
  type        = string
  default     = "latest"
}
variable "t_hp_admin_server_name" {
  description = "T-HP Admin サーバー名"
  type        = string
  default     = ""
}
variable "t_hp_front_server_name" {
  description = "T-HP Front サーバー名"
  type        = string
  default     = ""
}

variable "t_hp_customer_domain" {
  description = "T-HP 顧客ドメイン"
  type        = string
  default     = ""
}

variable "t_hp_admin_domain" {
  description = "T-HP 管理者ドメイン"
  type        = string
  default     = ""
}

variable "t_hp_admin_url" {
  description = "T-HP 管理者URL"
  type        = string
  default     = ""
}

variable "t_hp_aws_sqs_queue_name" {
  description = "T-HP 用のSQSキュー名"
  type        = string
  default     = ""
}
variable "t_hp_session_domain" {
  description = "T-HP セッションドメイン"
  type        = string
  default     = ""
}
variable "deploy_flg" {
  description = "Deploy Flag"
  type        = bool
  default     = false
}
variable "t_hp_front_url" {
  description = "T-HP Front URL"
  type        = string
  default     = ""
}
variable "t_sample_site_url" {
  description = "T-Sample Site URL"
  type        = string
  default     = ""
}
variable "aws_hp_static_bucket" {
  description = "AWS HP Static Bucket"
  type        = string
  default     = ""
}
variable "t_hp_site_url" {
  description = "T-HP Site URL"
  type        = string
  default     = ""
}
variable "t_hp_mail_from_address" {
  description = "T-HP Mail From Address"
  type        = string
  default     = ""
}

variable "redis_auth_token_secret_arn" {
  description = "Redis Auth Token Secret ARN"
  type        = string
}

variable "t_hp_cache_driver" {
  description = "T-HP Cache Driver"
  type        = string
  default     = "redis"
}