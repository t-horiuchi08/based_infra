# ECSクラスターの定義
resource "aws_ecs_cluster" "cluster" {
  name = "${var.environment}-${var.ecs_cluster_name}"
}

# アプリケーションECSタスク定義
resource "aws_ecs_task_definition" "app_task" {
  family                   = "${var.environment}-${var.ecs_cluster_name}-app"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.ecs_container_cpu__app
  memory                   = var.ecs_container_memory__app
  execution_role_arn       = var.ecs_task_execution_role_arn
  task_role_arn            = var.ecs_task_role_arn
  container_definitions    = jsonencode([
    {
      name         = "${var.environment}-${var.ecs_container_name__app_php}"
      image        = "${var.app_php_repository_url}:${var.image_tag}"
      essential    = true
      portMappings = [
        {
          containerPort = tonumber(var.ecs_container_port__php_build)
          hostPort      = tonumber(var.ecs_container_port__php_build)
        },
        {
          containerPort = tonumber(var.ecs_container_port__php_fpm)
          hostPort      = tonumber(var.ecs_container_port__php_fpm)
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options   = {
          "awslogs-group"         = "/ecs/${var.environment}-${var.ecs_cluster_name}-app-php-logs"
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "php"
        }
      }
      environment = [
        {
          name = "SERVER_NAME"
          value = var.server_name
        },
        {
          name = "CUSTOMER_DOMAIN"
          value = var.customer_domain
        },
        {
          name = "ADMIN_DOMAIN"
          value = var.admin_domain
        },
        {
          name = "ADMIN_API_DOMAIN"
          value = var.admin_api_domain
        },
        {
          name = "APP_DEBUG"
          value = var.app_debug
        },
        {
          name = "APP_URL"
          value = var.app_url
        },
        {
          name = "UPSTREAM_HOST"
          value = "127.0.0.1"
        },
        {
          name = "BROADCAST_DRIVER"
          value = var.broadcast_driver
        },
        {
          name = "CACHE_DRIVER"
          value = var.cache_driver
        },
        {
          name = "QUEUE_CONNECTION"
          value = var.queue_connection
        },
        {
          name = "AWS_SQS_QUEUE"
          value = var.aws_sqs_queue_name
        },
        {
          name = "AWS_SQS_PREFIX"
          value = var.sqs_queue_prefix
        },
        {
          name = "AWS_SQS_DEAD_LETTER_URL"
          value = var.sqs_dead_letter_queue_url
        },
        {
          name = "SESSION_DOMAIN"
          value = var.session_domain
        },
        {
          name = "SESSION_DRIVER"
          value = var.session_driver
        },
        {
          name = "SESSION_LIFETIME"
          value = var.session_lifetime
        },
        {
          name = "SESSION_COOKIE"
          value = var.session_cookie
        },
        {
          name = "SESSION_SECURE_COOKIE"
          value = var.session_secure_cookie
        },
        {
          name = "REDIS_HOST"
          value = var.redis_host
        },
        {
          name = "REDIS_PORT"
          value = var.redis_port
        },
        {
          name = "MAIL_DRIVER"
          value = var.mail_driver
        },
        {
          name = "MAIL_MAILER",
          value = var.mail_mailer
        },
        {
          name = "MAIL_HOST"
          value = var.mail_host
        },
        {
          name = "MAIL_PORT"
          value = var.mail_port
        },
        {
          name = "MAIL_USERNAME"
          value = var.mail_username
        },
        {
          name = "MAIL_PASSWORD"
          value = var.mail_password
        },
        {
          name = "MAIL_ENCRYPTION"
          value = var.mail_encryption
        },
        {
          name = "MAIL_FROM_ADDRESS"
          value = var.mail_from_address
        },
        {
          name = "MAIL_FROM_NAME"
          value = var.mail_from_name
        },
        {
          name = "IS_BATCH"
          value = "false"
        },
        {
          name = "AWS_BATCH_BUCKET"
          value = var.batch_bucket_name
        },
        {
          name = "STOCK_SHIPMENT_QUANTITY_LIST_DESTINATION_MAIL_TO_ADDRESS"
          value = var.stock_shipment_quantity_list_destination_mail_to_address
        },
        {
          name = "SAMPLE_SHIPPING_LIST_DESTINATION_MAIL_TO_ADDRESS"
          value = var.sample_shipping_list_destination_mail_to_address
        },
        {
          name = "KENALL_API_KEY"
          value = var.kenall_api_key
        },
        {
          name = "MERGE_NOTIFICATION_SPACE_URL"
          value = var.merge_notification_space_url
        },
        {
          name = "COGNITO_DOMAIN"
          value = var.cognito_domain
        },
        {
          name = "COGNITO_CLIENT_ID"
          value = var.cognito_client_id
        },
        {
          name = "COGNITO_CLIENT_SECRET"
          value = var.cognito_client_secret
        },
        {
          name = "COGNITO_USER_POOL_ID"
          value = var.cognito_user_pool_id
        },
        {
          name = "COGNITO_JWKS_URL"
          value = var.cognito_jwks_url
        },
        {
          name = "AWS_BUCKET_PHOTO_SHARE"
          value = var.aws_bucket_photo_share
        },
        {
          name = "SSO_T_SAMPLE_SITE_URL"
          value = var.t_sample_site_url
        },
        {
          name = "AWS_HP_STATIC_BUCKET"
          value = var.aws_hp_static_bucket
        },
        {
          name = "SSO_T_HP_SITE_URL"
          value = var.t_hp_site_url
        }
      ]
      secrets = [
        {
          name = "DB_HOST"
          valueFrom = "${var.rds_credentials_arn}:writer_host::"
        },
        {
          name = "DB_USERNAME"
          valueFrom = "${var.rds_credentials_arn}:username::"
        },
        {
          name = "DB_PASSWORD"
          valueFrom = "${var.rds_credentials_arn}:password::"
        },
        {
          name = "DB_NAME"
          valueFrom = "${var.rds_credentials_arn}:dbname::"
        },
        {
          name = "GOOGLE_CLIENT_ID"
          valueFrom = "${var.google_client_credential_arn}:client_id::"
        },
        {
          name = "GOOGLE_CLIENT_SECRET"
          valueFrom = "${var.google_client_credential_arn}:client_secret::"
        },
        {
          name = "GOOGLE_AUTH"
          valueFrom="${var.google_client_credential_arn}:google_auth::"
        },
        {
          name = "GOOGLE_REDIRECT_URI"
          valueFrom = "${var.google_client_credential_arn}:redirect_uri::"
        },
        {
          name = "SSO_JWT_SECRET"
          valueFrom = "${var.t_hp_sso_credentials_version_arn}:t_hp_sso_jwt_secret::"
        },
        {
          name = "REDIS_PASSWORD"
          valueFrom = "${var.redis_auth_token_secret_arn}:auth_token::"
        }
      ]
      healthCheck = {
        command     = ["CMD-SHELL", "curl -f http://localhost/healthcheck || exit 1"]
        interval    = 30
        timeout     = 5
        retries     = 3
        startPeriod = 0
      }
      managedAgents = {
        enabled = true
      }
      metadataOptions: {
        httpEndpoint: "enabled",
        httpPutResponseHopLimit: 2,
        httpTokens: "required"
      }
    },
    {
      name = "${var.environment}-${var.ecs_container_name__app_nginx}"
      image = "${var.app_nginx_repository_url}:${var.image_tag}"
      essential = true
      portMappings = [
        {
          containerPort = tonumber(var.ecs_container_port__nginx)
          hostPort = tonumber(var.ecs_container_port__nginx)
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group" = "/ecs/${var.environment}-${var.ecs_cluster_name}-app-nginx-logs"
          "awslogs-region" = var.region
          "awslogs-stream-prefix" = "nginx"
        }
      }
      environment = [
        {
          name = "SERVER_NAME"
          value = var.server_name
        },
        {
          name = "CUSTOMER_DOMAIN"
          value = var.customer_domain
        },
        {
          name = "ADMIN_DOMAIN"
          value = var.admin_domain
        },
        {
          name = "APP_ENV"
          value = var.environment
        },
        {
          name = "APP_DEBUG"
          value = var.app_debug
        },
        {
          name = "APP_URL"
          value = var.app_url
        },
        {
          name = "UPSTREAM_HOST"
          value = "127.0.0.1"
        },
        {
          name = "BROADCAST_DRIVER"
          value = var.broadcast_driver
        },
        {
          name = "CACHE_DRIVER"
          value = var.cache_driver
        },
        {
          name = "QUEUE_CONNECTION"
          value = var.queue_connection
        },
        {
          name = "AWS_SQS_QUEUE"
          value = var.aws_sqs_queue_name
        },
        {
          name = "AWS_SQS_PREFIX"
          value = var.sqs_queue_prefix
        },
        {
          name = "AWS_SQS_DEAD_LETTER_URL"
          value = var.sqs_dead_letter_queue_url
        },
        {
          name = "SESSION_DOMAIN"
          value = var.session_domain
        },
        {
          name = "SESSION_DRIVER"
          value = var.session_driver
        },
        {
          name = "SESSION_LIFETIME"
          value = var.session_lifetime
        },
        {
          name = "SESSION_COOKIE"
          value = var.session_cookie
        },
        {
          name = "SESSION_SECURE_COOKIE"
          value = var.session_secure_cookie
        },
        {
          name = "REDIS_HOST"
          value = var.redis_host
        },
        {
          name = "REDIS_PORT"
          value = var.redis_port
        },
        {
          name = "MAIL_MAILER",
          value = var.mail_mailer
        },
        {
          name = "MAIL_DRIVER"
          value = var.mail_driver
        },
        {
          name = "MAIL_HOST"
          value = var.mail_host
        },
        {
          name = "MAIL_PORT"
          value = var.mail_port
        },
        {
          name = "MAIL_USERNAME"
          value = var.mail_username
        },
        {
          name = "MAIL_PASSWORD"
          value = var.mail_password
        },
        {
          name = "MAIL_ENCRYPTION"
          value = var.mail_encryption
        },
        {
          name = "MAIL_FROM_ADDRESS"
          value = var.mail_from_address
        },
        {
          name = "MAIL_FROM_NAME"
          value = var.mail_from_name
        },
        {
          name = "IS_BATCH"
          value = "false"
        },
        {
          name = "AWS_BATCH_BUCKET"
          value = var.batch_bucket_name
        },
        {
          name = "STOCK_SHIPMENT_QUANTITY_LIST_DESTINATION_MAIL_TO_ADDRESS"
          value = var.stock_shipment_quantity_list_destination_mail_to_address
        },
        {
          name = "SAMPLE_SHIPPING_LIST_DESTINATION_MAIL_TO_ADDRESS"
          value = var.sample_shipping_list_destination_mail_to_address
        },
        {
          name = "KENALL_API_KEY"
          value = var.kenall_api_key
        },
        {
          name = "SEND_ORDERS_TO_DMK_CHAT_URL"
          value = var.send_orders_to_dmk_chat_url
        },
        {
          name = "MERGE_NOTIFICATION_SPACE_URL"
          value = var.merge_notification_space_url
        },
        {
          name = "COGNITO_DOMAIN"
          value = var.cognito_domain
        },
        {
          name = "COGNITO_CLIENT_ID"
          value = var.cognito_client_id
        },
        {
          name = "COGNITO_CLIENT_SECRET"
          value = var.cognito_client_secret
        },
        {
          name = "COGNITO_USER_POOL_ID"
          value = var.cognito_user_pool_id
        },
        {
          name = "COGNITO_JWKS_URL"
          value = var.cognito_jwks_url
        },
        {
          name = "AWS_BUCKET_PHOTO_SHARE"
          value = var.aws_bucket_photo_share
        },
        {
          name = "SSO_T_SAMPLE_SITE_URL"
          value = var.t_sample_site_url
        },
        {
          name = "AWS_HP_STATIC_BUCKET"
          value = var.aws_hp_static_bucket
        },
        {
          name = "SSO_T_HP_SITE_URL"
          value = var.t_hp_site_url
        }
      ]
      secrets = [
        {
          name = "DB_HOST"
          valueFrom = "${var.rds_credentials_arn}:writer_host::"
        },
        {
          name = "DB_USERNAME"
          valueFrom = "${var.rds_credentials_arn}:username::"
        },
        {
          name = "DB_PASSWORD"
          valueFrom = "${var.rds_credentials_arn}:password::"
        },
        {
          name = "DB_NAME"
          valueFrom = "${var.rds_credentials_arn}:dbname::"
        },
        {
          name = "GOOGLE_CLIENT_ID"
          valueFrom = "${var.google_client_credential_arn}:client_id::"
        },
        {
          name = "GOOGLE_CLIENT_SECRET"
          valueFrom = "${var.google_client_credential_arn}:client_secret::"
        },
        {
          name="GOOGLE_AUTH"
          valueFrom="${var.google_client_credential_arn}:google_auth::"
        },
        {
          name = "GOOGLE_REDIRECT_URI"
          valueFrom = "${var.google_client_credential_arn}:redirect_uri::"
        },
        {
          name = "DMK_ENDPOINT"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_endpoint::"
        },
        {
          name = "DMK_API_USER_ID"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_api_user_id::"
        },
        {
          name = "DMK_API_USER_PASSWORD"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_api_user_password::"
        },
        {
          name = "SSO_JWT_SECRET"
          valueFrom = "${var.t_hp_sso_credentials_version_arn}:t_hp_sso_jwt_secret::"
        },
        {
          name = "REDIS_PASSWORD"
          valueFrom = "${var.redis_auth_token_secret_arn}:auth_token::"
        }
      ]

      dependsOn = [
        {
          containerName = "${var.environment}-${var.ecs_container_name__app_php}"
          condition = "START"
        }
      ]
      managedAgents = {
        enabled = true
      }
      metadataOptions: {
        httpEndpoint: "enabled",
        httpPutResponseHopLimit: 2,
        httpTokens: "required"
      }
    }
  ])
}
# APIバッチ用ECSタスク定義
resource "aws_ecs_task_definition" "batch_task" {
  family                   = "${var.environment}-${var.ecs_cluster_name}-batch"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.ecs_container_cpu__batch
  memory                   = var.ecs_container_memory__batch
  execution_role_arn       = var.ecs_task_execution_role_arn
  task_role_arn            = var.ecs_task_role_arn
  container_definitions    = jsonencode([
    {
      name         = "${var.environment}-${var.ecs_container_name__batch_php}"
      image        = "${var.app_php_repository_url}:${var.image_tag}"
      essential    = true
      portMappings = [
        {
          containerPort = tonumber(var.ecs_container_port__php_build)
          hostPort      = tonumber(var.ecs_container_port__php_build)
        },
        {
          containerPort = tonumber(var.ecs_container_port__php_fpm)
          hostPort      = tonumber(var.ecs_container_port__php_fpm)
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options   = {
          "awslogs-group"         = "/ecs/${var.environment}-${var.ecs_cluster_name}-batch-php-logs"
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "php"
        }
      }
      environment = [
        {
          name = "SERVER_NAME"
          value = var.server_name
        },
        {
          name = "CUSTOMER_DOMAIN"
          value = var.customer_domain
        },
        {
          name = "ADMIN_DOMAIN"
          value = var.admin_domain
        },
        {
          name = "APP_ENV"
          value = var.environment
        },
        {
          name = "APP_DEBUG"
          value = var.app_debug
        },
        {
          name = "APP_URL"
          value = var.app_url
        },
        {
          name = "UPSTREAM_HOST"
          value = "127.0.0.1"
        },
        {
          name = "BROADCAST_DRIVER"
          value = var.broadcast_driver
        },
        {
          name = "CACHE_DRIVER"
          value = var.cache_driver
        },
        {
          name = "QUEUE_CONNECTION"
          value = var.queue_connection
        },
        {
          name = "SESSION_DOMAIN"
          value = var.session_domain
        },
        {
          name = "SESSION_DRIVER"
          value = var.session_driver
        },
        {
          name = "SESSION_LIFETIME"
          value = var.session_lifetime
        },
        {
          name = "SESSION_COOKIE"
          value = var.session_cookie
        },
        {
          name = "SESSION_SECURE_COOKIE"
          value = var.session_secure_cookie
        },
        {
          name = "REDIS_HOST"
          value = var.redis_host
        },
        {
          name = "REDIS_PORT"
          value = var.redis_port
        },
        {
          name = "MAIL_DRIVER"
          value = var.mail_driver
        },
        {
          name = "MAIL_MAILER",
          value = var.mail_mailer
        },
        {
          name = "MAIL_HOST"
          value = var.mail_host
        },
        {
          name = "MAIL_PORT"
          value = var.mail_port
        },
        {
          name = "MAIL_USERNAME"
          value = var.mail_username
        },
        {
          name = "MAIL_PASSWORD"
          value = var.mail_password
        },
        {
          name = "MAIL_ENCRYPTION"
          value = var.mail_encryption
        },
        {
          name = "MAIL_FROM_ADDRESS"
          value = var.mail_from_address
        },
        {
          name = "MAIL_FROM_NAME"
          value = var.mail_from_name
        },
        {
          name = "IS_BATCH"
          value = "true"
        },
        {
          name = "AWS_BATCH_BUCKET"
          value = var.batch_bucket_name
        },
        {
          name = "STOCK_SHIPMENT_QUANTITY_LIST_DESTINATION_MAIL_TO_ADDRESS"
          value = var.stock_shipment_quantity_list_destination_mail_to_address
        },
        {
          name = "SAMPLE_SHIPPING_LIST_DESTINATION_MAIL_TO_ADDRESS"
          value = var.sample_shipping_list_destination_mail_to_address
        },
        {
          name = "KENALL_API_KEY"
          value = var.kenall_api_key
        },
        {
          name = "SEND_ORDERS_TO_DMK_CHAT_URL"
          value = var.send_orders_to_dmk_chat_url
        },
        {
          name = "MERGE_NOTIFICATION_SPACE_URL"
          value = var.merge_notification_space_url
        },
        {
          name = "COGNITO_DOMAIN"
          value = var.cognito_domain
        },
        {
          name = "COGNITO_CLIENT_ID"
          value = var.cognito_client_id
        },
        {
          name = "COGNITO_CLIENT_SECRET"
          value = var.cognito_client_secret
        },
        {
          name = "COGNITO_USER_POOL_ID"
          value = var.cognito_user_pool_id
        },
        {
          name = "COGNITO_JWKS_URL"
          value = var.cognito_jwks_url
        },
        {
          name = "AWS_BUCKET_PHOTO_SHARE"
          value = var.aws_bucket_photo_share
        },
        {
          name = "SSO_T_SAMPLE_SITE_URL"
          value = var.t_sample_site_url
        },
        {
          name = "AWS_HP_STATIC_BUCKET"
          value = var.aws_hp_static_bucket
        },
        {
          name = "SSO_T_HP_SITE_URL"
          value = var.t_hp_site_url
        }
      ]
      secrets = [
        {
          name = "DB_HOST"
          valueFrom = "${var.rds_credentials_arn}:writer_host::"
        },
        {
          name = "DB_USERNAME"
          valueFrom = "${var.rds_credentials_arn}:username::"
        },
        {
          name = "DB_PASSWORD"
          valueFrom = "${var.rds_credentials_arn}:password::"
        },
        {
          name = "DB_NAME"
          valueFrom = "${var.rds_credentials_arn}:dbname::"
        },
        {
          name = "GOOGLE_CLIENT_ID"
          valueFrom = "${var.google_client_credential_arn}:client_id::"
        },
        {
          name = "GOOGLE_CLIENT_SECRET"
          valueFrom = "${var.google_client_credential_arn}:client_secret::"
        },
        {
          name = "GOOGLE_AUTH"
          valueFrom="${var.google_client_credential_arn}:google_auth::"
        },
        {
          name = "GOOGLE_REDIRECT_URI"
          valueFrom = "${var.google_client_credential_arn}:redirect_uri::"
        },
        {
          name = "DMK_ENDPOINT"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_endpoint::"
        },
        {
          name = "DMK_API_USER_ID"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_api_user_id::"
        },
        {
          name = "DMK_API_USER_PASSWORD"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_api_user_password::"
        },
        {
          name = "SSO_JWT_SECRET"
          valueFrom = "${var.t_hp_sso_credentials_version_arn}:t_hp_sso_jwt_secret::"
        },
        {
          name = "REDIS_PASSWORD"
          valueFrom = "${var.redis_auth_token_secret_arn}:auth_token::"
        }
      ]

      healthCheck = {
        command     = ["CMD-SHELL", "curl -f http://localhost/healthcheck || exit 1"]
        interval    = 30
        timeout     = 5
        retries     = 3
        startPeriod = 0
      }
      managedAgents = {
        enabled = true
      }
      metadataOptions: {
        httpEndpoint: "enabled",
        httpPutResponseHopLimit: 2,
        httpTokens: "required"
      }
    },
    {
      name = "${var.environment}-${var.ecs_container_name__batch_nginx}"
      image = "${var.app_nginx_repository_url}:${var.image_tag}"
      essential = true
      portMappings = [
        {
          containerPort = tonumber(var.ecs_container_port__nginx)
          hostPort = tonumber(var.ecs_container_port__nginx)
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group" = "/ecs/${var.environment}-${var.ecs_cluster_name}-batch-nginx-logs"
          "awslogs-region" = var.region
          "awslogs-stream-prefix" = "nginx"
        }
      }
      environment = [
        {
          name = "SERVER_NAME"
          value = var.server_name
        },
        {
          name = "CUSTOMER_DOMAIN"
          value = var.customer_domain
        },
        {
          name = "ADMIN_DOMAIN"
          value = var.admin_domain
        },
        {
          name = "APP_ENV"
          value = var.environment
        },
        {
          name = "APP_DEBUG"
          value = var.app_debug
        },
        {
          name = "APP_URL"
          value = var.app_url
        },
        {
          name = "UPSTREAM_HOST"
          value = "127.0.0.1"
        },
        {
          name = "BROADCAST_DRIVER"
          value = var.broadcast_driver
        },
        {
          name = "CACHE_DRIVER"
          value = var.cache_driver
        },
        {
          name = "QUEUE_CONNECTION"
          value = var.queue_connection
        },
        {
          name = "SESSION_DRIVER"
          value = var.session_driver
        },
        {
          name = "SESSION_DOMAIN"
          value = var.session_domain
        },
        {
          name = "SESSION_LIFETIME"
          value = var.session_lifetime
        },
        {
          name = "SESSION_COOKIE"
          value = var.session_cookie
        },
        {
          name = "SESSION_SECURE_COOKIE"
          value = var.session_secure_cookie
        },
        {
          name = "REDIS_HOST"
          value = var.redis_host
        },
        {
          name = "REDIS_PORT"
          value = var.redis_port
        },
        {
          name = "MAIL_DRIVER"
          value = var.mail_driver
        },
        {
          name = "MAIL_MAILER",
          value = var.mail_mailer
        },
        {
          name = "MAIL_HOST"
          value = var.mail_host
        },
        {
          name = "MAIL_PORT"
          value = var.mail_port
        },
        {
          name = "MAIL_USERNAME"
          value = var.mail_username
        },
        {
          name = "MAIL_PASSWORD"
          value = var.mail_password
        },
        {
          name = "MAIL_ENCRYPTION"
          value = var.mail_encryption
        },
        {
          name = "MAIL_FROM_ADDRESS"
          value = var.mail_from_address
        },
        {
          name = "MAIL_FROM_NAME"
          value = var.mail_from_name
        },
        {
          name = "IS_BATCH"
          value = "false"
        },
        {
          name = "AWS_BATCH_BUCKET"
          value = var.batch_bucket_name
        },
        {
          name = "STOCK_SHIPMENT_QUANTITY_LIST_DESTINATION_MAIL_TO_ADDRESS"
          value = var.stock_shipment_quantity_list_destination_mail_to_address
        },
        {
          name = "SAMPLE_SHIPPING_LIST_DESTINATION_MAIL_TO_ADDRESS"
          value = var.sample_shipping_list_destination_mail_to_address
        },
        {
          name = "KENALL_API_KEY"
          value = var.kenall_api_key
        },
        {
          name = "SEND_ORDERS_TO_DMK_CHAT_URL"
          value = var.send_orders_to_dmk_chat_url
        },
        {
          name = "MERGE_NOTIFICATION_SPACE_URL"
          value = var.merge_notification_space_url
        },
        {
          name = "COGNITO_DOMAIN"
          value = var.cognito_domain
        },
        {
          name = "COGNITO_CLIENT_ID"
          value = var.cognito_client_id
        },
        {
          name = "COGNITO_CLIENT_SECRET"
          value = var.cognito_client_secret
        },
        {
          name = "COGNITO_USER_POOL_ID"
          value = var.cognito_user_pool_id
        },
        {
          name = "COGNITO_JWKS_URL"
          value = var.cognito_jwks_url
        },
        {
          name = "AWS_BUCKET_PHOTO_SHARE"
          value = var.aws_bucket_photo_share
        },
        {
          name = "SSO_T_SAMPLE_SITE_URL"
          value = var.t_sample_site_url
        },
        {
          name = "AWS_HP_STATIC_BUCKET"
          value = var.aws_hp_static_bucket
        },
        {
          name = "SSO_T_HP_SITE_URL"
          value = var.t_hp_site_url
        }
      ]
      secrets = [
        {
          name = "DB_HOST"
          valueFrom = "${var.rds_credentials_arn}:writer_host::"
        },
        {
          name = "DB_USERNAME"
          valueFrom = "${var.rds_credentials_arn}:username::"
        },
        {
          name = "DB_PASSWORD"
          valueFrom = "${var.rds_credentials_arn}:password::"
        },
        {
          name = "DB_NAME"
          valueFrom = "${var.rds_credentials_arn}:dbname::"
        },
        {
          name = "GOOGLE_CLIENT_ID"
          valueFrom = "${var.google_client_credential_arn}:client_id::"
        },
        {
          name = "GOOGLE_CLIENT_SECRET"
          valueFrom = "${var.google_client_credential_arn}:client_secret::"
        },
        {
          name="GOOGLE_AUTH"
          valueFrom="${var.google_client_credential_arn}:google_auth::"
        },
        {
          name = "GOOGLE_REDIRECT_URI"
          valueFrom = "${var.google_client_credential_arn}:redirect_uri::"
        },
        {
          name = "DMK_ENDPOINT"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_endpoint::"
        },
        {
          name = "DMK_API_USER_ID"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_api_user_id::"
        },
        {
          name = "DMK_API_USER_PASSWORD"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_api_user_password::"
        },
        {
          name = "REDIS_PASSWORD"
          valueFrom = "${var.redis_auth_token_secret_arn}:auth_token::"
        }
      ]
      dependsOn = [
        {
          containerName = "${var.environment}-${var.ecs_container_name__batch_php}"
          condition = "START"
        }
      ]
      managedAgents = {
        enabled = true
      }
      metadataOptions: {
        httpEndpoint: "enabled",
        httpPutResponseHopLimit: 2,
        httpTokens: "required"
      }
    },
  ])
}
# ALBを取得
data "aws_alb" "alb" {
  name = "${var.environment}-${var.ecs_app_alb_name}-alb"
}
# ALBターゲットグループを取得
data "aws_alb_target_group" "https_target_group" {
  name = "${var.environment}-${var.ecs_app_alb_name}-https-tg"
}
# ALBリスナーを取得
data "aws_alb_listener" "http_listener" {
  load_balancer_arn = data.aws_alb.alb.arn
  port              = 80
}
data "aws_alb_listener" "https_listener" {
  load_balancer_arn = data.aws_alb.alb.arn
  port              = 443
}
// サービスディスカバリーのプライベートDNSネームスペースを取得
data "aws_service_discovery_service" "my_service" {
  name = "${var.environment}-${var.ecs_service_name__app}"
  namespace_id = var.namespace_id
}
# App用ECSサービス定義
resource "aws_ecs_service" "app_service" {
  name            = "${var.environment}-${var.ecs_service_name__app}"
  cluster         = aws_ecs_cluster.cluster.id
  task_definition = data.aws_ecs_task_definition.app_task.arn
  desired_count   = var.ecs_service_desired_count__app
  launch_type     = "FARGATE"
  enable_execute_command = true
  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [var.service_security_group__app]
    assign_public_ip = false
  }
  load_balancer {
    target_group_arn = data.aws_alb_target_group.https_target_group.arn
    container_name   = "${var.environment}-${var.ecs_container_name__app_nginx}"
    container_port   = tonumber(var.ecs_container_port__nginx)
  }
  service_registries {
    registry_arn = data.aws_service_discovery_service.my_service.arn
  }

  depends_on = [
    data.aws_alb_listener.https_listener,
    data.aws_alb_listener.http_listener,
    aws_ecs_task_definition.app_task
  ]
  lifecycle {
    ignore_changes = [
      desired_count
    ]
  }
}
# Batch用ECSサービス定義
resource "aws_ecs_service" "batch_service" {
  name = "${var.environment}-${var.ecs_service_name__batch}"
  cluster = aws_ecs_cluster.cluster.arn
  task_definition = data.aws_ecs_task_definition.batch_task.arn
  desired_count = var.ecs_service_desired_count__batch # ディレプリケーション数を指定
  launch_type = var.ecs_service_launch_type
  enable_execute_command = true

  network_configuration {
    subnets = var.private_subnet_ids
    security_groups  = [var.service_security_group__batch]
    assign_public_ip = true
  }
  service_registries {
    registry_arn = data.aws_service_discovery_service.my_service.arn
  }
  depends_on = [
    aws_ecs_task_definition.batch_task
  ]
  lifecycle {
    ignore_changes = [
      desired_count
    ]
  }
}

data "aws_ecs_task_definition" "app_task" {
  task_definition = aws_ecs_task_definition.app_task.family
}
data "aws_ecs_task_definition" "batch_task" {
  task_definition = aws_ecs_task_definition.batch_task.family
}

/**
t-pocket対応
*/
resource "aws_ecs_task_definition" "t_pocket_task" {
  family                   = "${var.environment}-t-pocket-app"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.ecs_container_cpu__batch
  memory                   = var.ecs_container_memory__batch
  execution_role_arn       = var.ecs_task_execution_role_arn
  task_role_arn            = var.ecs_task_role_arn
  container_definitions    = jsonencode([
    {
      name         = "${var.environment}-${var.ecs_container_name__t_pocket_php}"
      image        = "${var.t_pocket_php_repository_url}:${var.t_pocket_image_tag}"
      essential    = true
      portMappings = [
        {
          containerPort = tonumber(var.ecs_container_port__php_build)
          hostPort      = tonumber(var.ecs_container_port__php_build)
        },
        {
          containerPort = tonumber(var.ecs_container_port__php_fpm)
          hostPort      = tonumber(var.ecs_container_port__php_fpm)
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options   = {
          "awslogs-group"         = "/ecs/${var.environment}-${var.ecs_cluster_name}-t-pocket-php-logs"
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "php"
        }
      }
      environment = [
        {
          name = "SERVER_NAME"
          value = var.t_pocket_server_name
        },
        {
          name = "APP_DEBUG"
          value = var.app_debug
        },
        {
          name = "APP_URL"
          value = var.t_pocket_app_url
        },
        {
          name = "UPSTREAM_HOST"
          value = "127.0.0.1"
        },
        {
          name = "BROADCAST_DRIVER"
          value = var.broadcast_driver
        },
        {
          name = "CACHE_DRIVER"
          value = var.cache_driver
        },
        {
          name = "QUEUE_CONNECTION"
          value = var.queue_connection
        },
        {
          name = "AWS_SQS_QUEUE"
          value = var.t_pocket_aws_sqs_queue_name
        },
        {
          name = "AWS_SQS_PREFIX"
          value = var.sqs_queue_prefix
        },
        {
          name = "AWS_SQS_DEAD_LETTER_URL"
          value = var.t_pocket_sqs_dead_letter_queue_url
        },
        {
          name = "SESSION_DOMAIN"
          value = var.t_pocket_session_domain
        },
        {
          name = "SESSION_DRIVER"
          value = var.session_driver
        },
        {
          name = "SESSION_LIFETIME"
          value = var.session_lifetime
        },
        {
          name = "SESSION_COOKIE"
          value = var.session_cookie
        },
        {
          name = "SESSION_SECURE_COOKIE"
          value = var.session_secure_cookie
        },
        {
          name = "REDIS_HOST"
          value = var.redis_host
        },
        {
          name = "REDIS_PORT"
          value = var.redis_port
        },
        {
          name = "MAIL_DRIVER"
          value = var.mail_driver
        },
        {
          name = "MAIL_MAILER",
          value = var.mail_mailer
        },
        {
          name = "MAIL_HOST"
          value = var.mail_host
        },
        {
          name = "MAIL_PORT"
          value = var.mail_port
        },
        {
          name = "MAIL_USERNAME"
          value = var.mail_username
        },
        {
          name = "MAIL_PASSWORD"
          value = var.mail_password
        },
        {
          name = "MAIL_ENCRYPTION"
          value = var.mail_encryption
        },
        {
          name = "MAIL_FROM_ADDRESS"
          value = var.mail_from_address
        },
        {
          name = "MAIL_FROM_NAME"
          value = var.mail_from_name
        },
        {
          name = "COGNITO_DOMAIN"
          value = var.cognito_domain
        },
        {
          name = "COGNITO_CLIENT_ID"
          value = var.cognito_client_id
        },
        {
          name = "COGNITO_CLIENT_SECRET"
          value = var.cognito_client_secret
        },
        {
          name = "COGNITO_USER_POOL_ID"
          value = var.cognito_user_pool_id
        },
        {
          name = "COGNITO_JWKS_URL"
          value = var.cognito_jwks_url
        },
        {
          name = "MERGE_NOTIFICATION_SPACE_URL"
          value = var.merge_notification_space_url
        },
        {
          name = "KENALL_API_KEY"
          value = var.kenall_api_key
        }
      ]
      secrets = [
        {
          name = "DB_HOST"
          valueFrom = "${var.rds_credentials_arn}:writer_host::"
        },
        {
          name = "DB_USERNAME"
          valueFrom = "${var.rds_credentials_arn}:username::"
        },
        {
          name = "DB_PASSWORD"
          valueFrom = "${var.rds_credentials_arn}:password::"
        },
        {
          name = "DB_NAME"
          valueFrom = "${var.rds_credentials_arn}:dbname::"
        },
        {
          name = "GOOGLE_CLIENT_ID"
          valueFrom = "${var.google_client_credential_arn}:client_id::"
        },
        {
          name = "GOOGLE_CLIENT_SECRET"
          valueFrom = "${var.google_client_credential_arn}:client_secret::"
        },
        {
          name = "GOOGLE_AUTH"
          valueFrom="${var.google_client_credential_arn}:google_auth::"
        },
        {
          name = "GOOGLE_REDIRECT_URI"
          valueFrom = "${var.google_client_credential_arn}:redirect_uri::"
        },
        {
          name = "REDIS_PASSWORD"
          valueFrom = "${var.redis_auth_token_secret_arn}:auth_token::"
        }
      ]
      healthCheck = {
        command     = ["CMD-SHELL", "curl -f http://localhost/healthcheck || exit 1"]
        interval    = 30
        timeout     = 5
        retries     = 3
        startPeriod = 0
      }
      managedAgents = {
        enabled = true
      }
      metadataOptions: {
        httpEndpoint: "enabled",
        httpPutResponseHopLimit: 2,
        httpTokens: "required"
      }
    },
    {
      name = "${var.environment}-${var.ecs_container_name__t_pocket_nginx}"
      image = "${var.t_pocket_nginx_repository_url}:${var.t_pocket_image_tag}"
      essential = true
      portMappings = [
        {
          containerPort = tonumber(var.ecs_container_port__nginx)
          hostPort = tonumber(var.ecs_container_port__nginx)
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group" = "/ecs/${var.environment}-${var.ecs_cluster_name}-t-pocket-nginx-logs"
          "awslogs-region" = var.region
          "awslogs-stream-prefix" = "nginx"
        }
      }
      environment = [
        {
          name = "SERVER_NAME"
          value = var.t_pocket_server_name
        },
        {
          name = "APP_DEBUG"
          value = var.app_debug
        },
        {
          name = "APP_URL"
          value = var.t_pocket_app_url
        },
        {
          name = "UPSTREAM_HOST"
          value = "127.0.0.1"
        },
        {
          name = "BROADCAST_DRIVER"
          value = var.broadcast_driver
        },
        {
          name = "CACHE_DRIVER"
          value = var.cache_driver
        },
        {
          name = "QUEUE_CONNECTION"
          value = var.queue_connection
        },
        {
          name = "AWS_SQS_QUEUE"
          value = var.t_pocket_aws_sqs_queue_name
        },
        {
          name = "AWS_SQS_PREFIX"
          value = var.sqs_queue_prefix
        },
        {
          name = "AWS_SQS_DEAD_LETTER_URL"
          value = var.t_pocket_sqs_dead_letter_queue_url
        },
        {
          name = "SESSION_DOMAIN"
          value = var.t_pocket_session_domain
        },
        {
          name = "SESSION_DRIVER"
          value = var.session_driver
        },
        {
          name = "SESSION_LIFETIME"
          value = var.session_lifetime
        },
        {
          name = "SESSION_COOKIE"
          value = var.session_cookie
        },
        {
          name = "SESSION_SECURE_COOKIE"
          value = var.session_secure_cookie
        },
        {
          name = "REDIS_HOST"
          value = var.redis_host
        },
        {
          name = "REDIS_PORT"
          value = var.redis_port
        },
        {
          name = "MAIL_DRIVER"
          value = var.mail_driver
        },
        {
          name = "MAIL_MAILER",
          value = var.mail_mailer
        },
        {
          name = "MAIL_HOST"
          value = var.mail_host
        },
        {
          name = "MAIL_PORT"
          value = var.mail_port
        },
        {
          name = "MAIL_USERNAME"
          value = var.mail_username
        },
        {
          name = "MAIL_PASSWORD"
          value = var.mail_password
        },
        {
          name = "MAIL_ENCRYPTION"
          value = var.mail_encryption
        },
        {
          name = "MAIL_FROM_ADDRESS"
          value = var.mail_from_address
        },
        {
          name = "MAIL_FROM_NAME"
          value = var.mail_from_name
        },
        {
          name = "COGNITO_DOMAIN"
          value = var.cognito_domain
        },
        {
          name = "COGNITO_CLIENT_ID"
          value = var.cognito_client_id
        },
        {
          name = "COGNITO_CLIENT_SECRET"
          value = var.cognito_client_secret
        },
        {
          name = "COGNITO_USER_POOL_ID"
          value = var.cognito_user_pool_id
        },
        {
          name = "COGNITO_JWKS_URL"
          value = var.cognito_jwks_url
        },
        {
          name = "MERGE_NOTIFICATION_SPACE_URL"
          value = var.merge_notification_space_url
        }
      ]
      secrets = [
        {
          name = "DB_HOST"
          valueFrom = "${var.rds_credentials_arn}:writer_host::"
        },
        {
          name = "DB_USERNAME"
          valueFrom = "${var.rds_credentials_arn}:username::"
        },
        {
          name = "DB_PASSWORD"
          valueFrom = "${var.rds_credentials_arn}:password::"
        },
        {
          name = "DB_NAME"
          valueFrom = "${var.rds_credentials_arn}:dbname::"
        },
        {
          name = "GOOGLE_CLIENT_ID"
          valueFrom = "${var.google_client_credential_arn}:client_id::"
        },
        {
          name = "GOOGLE_CLIENT_SECRET"
          valueFrom = "${var.google_client_credential_arn}:client_secret::"
        },
        {
          name = "GOOGLE_AUTH"
          valueFrom="${var.google_client_credential_arn}:google_auth::"
        },
        {
          name = "GOOGLE_REDIRECT_URI"
          valueFrom = "${var.google_client_credential_arn}:redirect_uri::"
        },
        {
          name = "DMK_ENDPOINT"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_endpoint::"
        },
        {
          name = "DMK_API_USER_ID"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_api_user_id::"
        },
        {
          name = "DMK_API_USER_PASSWORD"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_api_user_password::"
        },
        {
          name = "REDIS_PASSWORD"
          valueFrom = "${var.redis_auth_token_secret_arn}:auth_token::"
        }
      ]

      dependsOn = [
        {
          containerName = "${var.environment}-${var.ecs_container_name__t_pocket_php}"
          condition = "START"
        }
      ]
      managedAgents = {
        enabled = true
      }
      metadataOptions: {
        httpEndpoint: "enabled",
        httpPutResponseHopLimit: 2,
        httpTokens: "required"
      }
    }
  ])
}

// t-pocket用のサービスディスカバリー
data "aws_service_discovery_service" "my_service_t_pocket" {
  name = "${var.environment}-${var.ecs_service_name__t_pocket_app}"
  namespace_id = var.t_pocket_namespace_id
}

resource "aws_ecs_service" "t_pocket_service" {
  name = "${var.environment}-${var.ecs_service_name__t_pocket_app}"
  cluster = aws_ecs_cluster.cluster.arn
  task_definition = aws_ecs_task_definition.t_pocket_task.arn
  desired_count   = var.ecs_service_desired_count__t_pocket
  launch_type     = "FARGATE"
  enable_execute_command = true
  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [var.service_security_group__app]
    assign_public_ip = false
  }
  load_balancer {
    target_group_arn = var.t_pocket_target_group_arn
    container_name   = "${var.environment}-${var.ecs_container_name__t_pocket_nginx}"
    container_port   = tonumber(var.ecs_container_port__nginx)
  }
  service_registries {
    registry_arn = data.aws_service_discovery_service.my_service_t_pocket.arn
  }

  depends_on = [
    data.aws_alb_listener.https_listener,
    data.aws_alb_listener.http_listener,
    aws_ecs_task_definition.t_pocket_task
  ]
  lifecycle {
    ignore_changes = [
      desired_count
    ]
  }
}

data "aws_ecs_task_definition" "t_pocket_task" {
  task_definition = aws_ecs_task_definition.t_pocket_task.family
}

# SQSキューワーカー用のタスク定義 (t-sample)
resource "aws_ecs_task_definition" "queue_worker_task" {
  family                   = "${var.environment}-queue-worker"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.ecs_container_cpu__batch
  memory                   = var.ecs_container_memory__batch
  execution_role_arn       = var.ecs_task_execution_role_arn
  task_role_arn            = var.ecs_task_role_arn
  container_definitions    = jsonencode([
    {
      name      = "${var.environment}-queue-worker"
      image     = "${var.app_php_repository_url}:${var.image_tag}"
      essential = true
      command = ["php", "artisan", "queue:work", "sqs", "--tries=3", "--sleep=3"]

      logConfiguration = {
        logDriver = "awslogs"
        options   = {
          "awslogs-group"         = "/ecs/${var.environment}-queue-worker-logs"
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "ecs"
        }
      }

      environment = [
        {
          name = "SERVER_NAME"
          value = var.server_name
        },
        {
          name = "CUSTOMER_DOMAIN"
          value = var.customer_domain
        },
        {
          name = "ADMIN_DOMAIN"
          value = var.admin_domain
        },
        {
          name = "ADMIN_API_DOMAIN"
          value = var.admin_api_domain
        },
        {
          name = "APP_ENV",
          value = var.environment
        },
        {
          name = "APP_DEBUG"
          value = var.app_debug
        },
        {
          name = "APP_URL"
          value = var.app_url
        },
        {
          name = "UPSTREAM_HOST"
          value = "127.0.0.1"
        },
        {
          name = "BROADCAST_DRIVER"
          value = var.broadcast_driver
        },
        {
          name = "CACHE_DRIVER"
          value = var.cache_driver
        },
        {
          name = "QUEUE_CONNECTION"
          value = var.queue_connection
        },
        {
          name = "AWS_DEFAULT_REGION"
          value = var.region
        },
        {
          name = "AWS_SQS_QUEUE"
          value = var.aws_sqs_queue_name
        },
        {
          name = "AWS_SQS_PREFIX"
          value = var.sqs_queue_prefix
        },
        {
          name = "AWS_SQS_DEAD_LETTER_URL"
          value = var.sqs_dead_letter_queue_url
        },
        {
          name = "SESSION_DOMAIN"
          value = var.session_domain
        },
        {
          name = "SESSION_DRIVER"
          value = var.session_driver
        },
        {
          name = "SESSION_LIFETIME"
          value = var.session_lifetime
        },
        {
          name = "SESSION_COOKIE"
          value = var.session_cookie
        },
        {
          name = "SESSION_SECURE_COOKIE"
          value = var.session_secure_cookie
        },
        {
          name = "REDIS_HOST"
          value = var.redis_host
        },
        {
          name = "REDIS_PORT"
          value = var.redis_port
        },
        {
          name = "MAIL_DRIVER"
          value = var.mail_driver
        },
        {
          name = "MAIL_MAILER",
          value = var.mail_mailer
        },
        {
          name = "MAIL_HOST"
          value = var.mail_host
        },
        {
          name = "MAIL_PORT"
          value = var.mail_port
        },
        {
          name = "MAIL_USERNAME"
          value = var.mail_username
        },
        {
          name = "MAIL_PASSWORD"
          value = var.mail_password
        },
        {
          name = "MAIL_ENCRYPTION"
          value = var.mail_encryption
        },
        {
          name = "MAIL_FROM_ADDRESS"
          value = var.mail_from_address
        },
        {
          name = "MAIL_FROM_NAME"
          value = var.mail_from_name
        },
        {
          name = "IS_BATCH"
          value = "false"
        },
        {
          name = "AWS_BATCH_BUCKET"
          value = var.batch_bucket_name
        },
        {
          name = "STOCK_SHIPMENT_QUANTITY_LIST_DESTINATION_MAIL_TO_ADDRESS"
          value = var.stock_shipment_quantity_list_destination_mail_to_address
        },
        {
          name = "SAMPLE_SHIPPING_LIST_DESTINATION_MAIL_TO_ADDRESS"
          value = var.sample_shipping_list_destination_mail_to_address
        },
        {
          name = "KENALL_API_KEY"
          value = var.kenall_api_key
        },
        {
          name = "SEND_ORDERS_TO_DMK_CHAT_URL"
          value = var.send_orders_to_dmk_chat_url
        },
        {
          name = "MERGE_NOTIFICATION_SPACE_URL"
          value = var.merge_notification_space_url
        },
        {
          name = "COGNITO_DOMAIN"
          value = var.cognito_domain
        },
        {
          name = "COGNITO_CLIENT_ID"
          value = var.cognito_client_id
        },
        {
          name = "COGNITO_CLIENT_SECRET"
          value = var.cognito_client_secret
        },
        {
          name = "COGNITO_USER_POOL_ID"
          value = var.cognito_user_pool_id
        },
        {
          name = "COGNITO_JWKS_URL"
          value = var.cognito_jwks_url
        },
        {
          name = "AWS_BUCKET_PHOTO_SHARE"
          value = var.aws_bucket_photo_share
        }
      ]

      secrets = [
        {
          name = "DB_HOST"
          valueFrom = "${var.rds_credentials_arn}:writer_host::"
        },
        {
          name = "DB_USERNAME"
          valueFrom = "${var.rds_credentials_arn}:username::"
        },
        {
          name = "DB_PASSWORD"
          valueFrom = "${var.rds_credentials_arn}:password::"
        },
        {
          name = "DB_NAME"
          valueFrom = "${var.rds_credentials_arn}:dbname::"
        },
        {
          name = "GOOGLE_CLIENT_ID"
          valueFrom = "${var.google_client_credential_arn}:client_id::"
        },
        {
          name = "GOOGLE_CLIENT_SECRET"
          valueFrom = "${var.google_client_credential_arn}:client_secret::"
        },
        {
          name = "GOOGLE_AUTH"
          valueFrom="${var.google_client_credential_arn}:google_auth::"
        },
        {
          name = "GOOGLE_REDIRECT_URI"
          valueFrom = "${var.google_client_credential_arn}:redirect_uri::"
        },
        {
          name = "DMK_ENDPOINT"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_endpoint::"
        },
        {
          name = "DMK_API_USER_ID"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_api_user_id::"
        },
        {
          name = "DMK_API_USER_PASSWORD"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_api_user_password::"
        },
        {
          name = "REDIS_PASSWORD"
          valueFrom = "${var.redis_auth_token_secret_arn}:auth_token::"
        }
      ]
    }
  ])
}

# CloudWatch Logs グループ (t-sample)は cloudwatchモジュールに移動しました

# SQSキューワーカーサービス (t-sample)
resource "aws_ecs_service" "queue_worker_service" {
  name            = "${var.environment}-queue-worker-service"
  cluster         = aws_ecs_cluster.cluster.id
  task_definition = aws_ecs_task_definition.queue_worker_task.arn
  desired_count   = 0
  launch_type     = "FARGATE"
  enable_execute_command = true

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [var.service_security_group__app]
    assign_public_ip = false
  }

  lifecycle {
    ignore_changes = [
      desired_count
    ]
  }
}

# Auto Scaling設定 (t-sample)
resource "aws_appautoscaling_target" "queue_worker" {
  max_capacity       = 4
  min_capacity       = 0
  resource_id        = "service/${aws_ecs_cluster.cluster.name}/${aws_ecs_service.queue_worker_service.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

# CPU使用率によるスケーリング (t-sample)
resource "aws_appautoscaling_policy" "queue_worker_cpu" {
  name               = "cpu-scaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.queue_worker.resource_id
  scalable_dimension = aws_appautoscaling_target.queue_worker.scalable_dimension
  service_namespace  = aws_appautoscaling_target.queue_worker.service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value       = 70
    scale_in_cooldown  = 300
    scale_out_cooldown = 300
  }
}

# キュー深度によるスケーリング (t-sample)
resource "aws_appautoscaling_policy" "queue_worker_queue_depth" {
  name               = "queue-depth-scaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.queue_worker.resource_id
  scalable_dimension = aws_appautoscaling_target.queue_worker.scalable_dimension
  service_namespace  = aws_appautoscaling_target.queue_worker.service_namespace

  target_tracking_scaling_policy_configuration {
    customized_metric_specification {
      metric_name = "ApproximateNumberOfMessagesVisible"
      namespace   = "AWS/SQS"
      statistic   = "Sum"
      dimensions {
        name  = "QueueName"
        value = var.aws_sqs_queue_name
      }
    }
    target_value       = 10  # キューに10メッセージ以上あれば自動的にスケールアウト
    scale_in_cooldown  = 300
    scale_out_cooldown = 60  # キューが溜まったらすぐにスケールアウト
  }
}

# t-pocket用SQSキューワーカータスク定義
resource "aws_ecs_task_definition" "t_pocket_queue_worker_task" {
  family                   = "${var.environment}-t-pocket-queue-worker"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.ecs_container_cpu__batch
  memory                   = var.ecs_container_memory__batch
  execution_role_arn       = var.ecs_task_execution_role_arn
  task_role_arn            = var.ecs_task_role_arn
  container_definitions    = jsonencode([
    {
      name      = "${var.environment}-t-pocket-queue-worker"
      image     = "${var.t_pocket_php_repository_url}:${var.t_pocket_image_tag}"
      essential = true
      command = ["php", "artisan", "queue:work", "sqs", "--tries=3", "--sleep=3"]

      logConfiguration = {
        logDriver = "awslogs"
        options   = {
          "awslogs-group"         = "/ecs/${var.environment}-t-pocket-queue-worker-logs"
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "ecs"
        }
      }

      environment = [
        {
          name = "SERVER_NAME"
          value = var.t_pocket_server_name
        },
        {
          name = "APP_ENV",
          value = var.environment
        },
        {
          name = "APP_DEBUG"
          value = var.app_debug
        },
        {
          name = "APP_URL"
          value = var.t_pocket_app_url
        },
        {
          name = "UPSTREAM_HOST"
          value = "127.0.0.1"
        },
        {
          name = "BROADCAST_DRIVER"
          value = var.broadcast_driver
        },
        {
          name = "CACHE_DRIVER"
          value = var.cache_driver
        },
        {
          name = "QUEUE_CONNECTION"
          value = var.queue_connection
        },
        {
          name = "AWS_DEFAULT_REGION"
          value = var.region
        },
        {
          name = "AWS_SQS_QUEUE"
          value = var.t_pocket_aws_sqs_queue_name
        },
        {
          name = "AWS_SQS_PREFIX"
          value = var.sqs_queue_prefix
        },
        {
          name = "AWS_SQS_DEAD_LETTER_URL"
          value = var.t_pocket_sqs_dead_letter_queue_url
        },
        {
          name = "SESSION_DOMAIN"
          value = var.t_pocket_session_domain
        },
        {
          name = "SESSION_DRIVER"
          value = var.session_driver
        },
        {
          name = "SESSION_LIFETIME"
          value = var.session_lifetime
        },
        {
          name = "SESSION_COOKIE"
          value = var.session_cookie
        },
        {
          name = "SESSION_SECURE_COOKIE"
          value = var.session_secure_cookie
        },
        {
          name = "REDIS_HOST"
          value = var.redis_host
        },
        {
          name = "REDIS_PORT"
          value = var.redis_port
        },
        {
          name = "MAIL_DRIVER"
          value = var.mail_driver
        },
        {
          name = "MAIL_MAILER",
          value = var.mail_mailer
        },
        {
          name = "MAIL_HOST"
          value = var.mail_host
        },
        {
          name = "MAIL_PORT"
          value = var.mail_port
        },
        {
          name = "MAIL_USERNAME"
          value = var.mail_username
        },
        {
          name = "MAIL_PASSWORD"
          value = var.mail_password
        },
        {
          name = "MAIL_ENCRYPTION"
          value = var.mail_encryption
        },
        {
          name = "MAIL_FROM_ADDRESS"
          value = var.mail_from_address
        },
        {
          name = "MAIL_FROM_NAME"
          value = var.mail_from_name
        },
        {
          name = "IS_BATCH"
          value = "false"
        },
        {
          name = "AWS_BATCH_BUCKET"
          value = var.batch_bucket_name
        },
        {
          name = "COGNITO_DOMAIN"
          value = var.cognito_domain
        },
        {
          name = "COGNITO_CLIENT_ID"
          value = var.cognito_client_id
        },
        {
          name = "COGNITO_CLIENT_SECRET"
          value = var.cognito_client_secret
        },
        {
          name = "COGNITO_USER_POOL_ID"
          value = var.cognito_user_pool_id
        },
        {
          name = "COGNITO_JWKS_URL"
          value = var.cognito_jwks_url
        },
        {
          name = "MERGE_NOTIFICATION_SPACE_URL"
          value = var.merge_notification_space_url
        },
        {
          name = "AWS_BUCKET_PHOTO_SHARE"
          value = var.aws_bucket_photo_share
        }
      ]

      secrets = [
        {
          name = "DB_HOST"
          valueFrom = "${var.rds_credentials_arn}:writer_host::"
        },
        {
          name = "DB_USERNAME"
          valueFrom = "${var.rds_credentials_arn}:username::"
        },
        {
          name = "DB_PASSWORD"
          valueFrom = "${var.rds_credentials_arn}:password::"
        },
        {
          name = "DB_NAME"
          valueFrom = "${var.rds_credentials_arn}:dbname::"
        },
        {
          name = "GOOGLE_CLIENT_ID"
          valueFrom = "${var.google_client_credential_arn}:client_id::"
        },
        {
          name = "GOOGLE_CLIENT_SECRET"
          valueFrom = "${var.google_client_credential_arn}:client_secret::"
        },
        {
          name = "GOOGLE_AUTH"
          valueFrom="${var.google_client_credential_arn}:google_auth::"
        },
        {
          name = "GOOGLE_REDIRECT_URI"
          valueFrom = "${var.google_client_credential_arn}:redirect_uri::"
        },
        {
          name = "DMK_ENDPOINT"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_endpoint::"
        },
        {
          name = "DMK_API_USER_ID"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_api_user_id::"
        },
        {
          name = "DMK_API_USER_PASSWORD"
          valueFrom = "${var.dmk_api_credentials_version_arn}:dmk_api_user_password::"
        },
        {
          name = "REDIS_PASSWORD"
          valueFrom = "${var.redis_auth_token_secret_arn}:auth_token::"
        }
      ]
    }
  ])
}

# CloudWatch Logs グループ (t-pocket)は cloudwatchモジュールに移動しました

# SQSキューワーカーサービス (t-pocket)
resource "aws_ecs_service" "t_pocket_queue_worker_service" {
  name            = "${var.environment}-t-pocket-queue-worker-service"
  cluster         = aws_ecs_cluster.cluster.id
  task_definition = aws_ecs_task_definition.t_pocket_queue_worker_task.arn
  desired_count   = 0
  launch_type     = "FARGATE"
  enable_execute_command = true

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [var.service_security_group__app]
    assign_public_ip = false
  }

  lifecycle {
    ignore_changes = [
      desired_count
    ]
  }
}

# Auto Scaling設定 (t-pocket)
resource "aws_appautoscaling_target" "t_pocket_queue_worker" {
  max_capacity       = 4
  min_capacity       = 0
  resource_id        = "service/${aws_ecs_cluster.cluster.name}/${aws_ecs_service.t_pocket_queue_worker_service.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

# CPU使用率によるスケーリング (t-pocket)
resource "aws_appautoscaling_policy" "t_pocket_queue_worker_cpu" {
  name               = "t-pocket-cpu-scaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.t_pocket_queue_worker.resource_id
  scalable_dimension = aws_appautoscaling_target.t_pocket_queue_worker.scalable_dimension
  service_namespace  = aws_appautoscaling_target.t_pocket_queue_worker.service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value       = 70
    scale_in_cooldown  = 300
    scale_out_cooldown = 300
  }
}

# キュー深度によるスケーリング (t-pocket)
resource "aws_appautoscaling_policy" "t_pocket_queue_worker_queue_depth" {
  name               = "t-pocket-queue-depth-scaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.t_pocket_queue_worker.resource_id
  scalable_dimension = aws_appautoscaling_target.t_pocket_queue_worker.scalable_dimension
  service_namespace  = aws_appautoscaling_target.t_pocket_queue_worker.service_namespace

  target_tracking_scaling_policy_configuration {
    customized_metric_specification {
      metric_name = "ApproximateNumberOfMessagesVisible"
      namespace   = "AWS/SQS"
      statistic   = "Sum"
      dimensions {
        name  = "QueueName"
        value = var.t_pocket_aws_sqs_queue_name
      }
    }
    target_value       = 10  # キューに10メッセージ以上あれば自動的にスケールアウト
    scale_in_cooldown  = 300
    scale_out_cooldown = 60  # キューが溜まったらすぐにスケールアウト
  }
}


/**
t-hp対応
*/
# t-hp admin用のタスク定義
resource "aws_ecs_task_definition" "t_hp_admin_task" {
  count = var.environment == "staging" ? 1 : 0
  family                   = "${var.environment}-t-hp-admin"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.ecs_container_cpu__t_hp_admin_app
  memory                   = var.ecs_container_memory__t_hp_admin_app
  execution_role_arn       = var.ecs_task_execution_role_arn
  task_role_arn            = var.ecs_task_role_arn
  container_definitions    = jsonencode([
    {
      name = "${var.environment}-t-hp-admin-php"
      image = "${var.t_hp_app_php_repository_url}:${var.t_hp_image_tag}"
      essential = true
      portMappings = [
        {
          containerPort = tonumber(var.ecs_container_port__php_build)
          hostPort      = tonumber(var.ecs_container_port__php_build)
        },
        {
          containerPort = tonumber(var.ecs_container_port__php_fpm)
          hostPort      = tonumber(var.ecs_container_port__php_fpm)
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group" = "/ecs/${var.environment}-t-hp-admin-php-logs"
          "awslogs-region" = var.region
          "awslogs-stream-prefix" = "php"
        }
      }
      environment = [
        {
          name = "SERVER_NAME"
          value = var.t_hp_admin_server_name
        },
        {
          name = "CUSTOMER_DOMAIN"
          value = var.t_hp_customer_domain
        },
        {
          name = "ADMIN_DOMAIN"
          value = var.t_hp_admin_domain
        },
        {
          name = "APP_ENV"
          value = var.environment
        },
        {
          name = "APP_DEBUG"
          value = var.app_debug
        },
        {
          name = "APP_URL"
          value = var.t_hp_admin_url
        },
        {
          name = "UPSTREAM_HOST"
          value = "127.0.0.1"
        },
        {
          name = "BROADCAST_DRIVER"
          value = var.broadcast_driver
        },
        {
          name = "CACHE_DRIVER"
          value = var.cache_driver
        },
        {
          name = "QUEUE_CONNECTION"
          value = var.queue_connection
        },
        {
          name = "AWS_DEFAULT_REGION"
          value = var.region
        },
        {
          name = "AWS_SQS_QUEUE"
          value = var.t_hp_aws_sqs_queue_name
        },
        {
          name = "AWS_SQS_PREFIX"
          value = var.sqs_queue_prefix
        },
        {
          name = "SESSION_DOMAIN"
          value = var.t_hp_session_domain
        },
        {
          name = "SESSION_COOKIE"
          value = var.session_cookie
        },
        {
          name = "SESSION_SECURE_COOKIE"
          value = var.session_secure_cookie
        },
        {
          name = "REDIS_HOST"
          value = var.redis_host
        },
        {
          name = "REDIS_PORT"
          value = var.redis_port
        },
        {
          name = "MAIL_DRIVER"
          value = var.mail_driver
        },
        {
          name = "MAIL_MAILER",
          value = var.mail_mailer
        },
        {
          name = "MAIL_HOST"
          value = var.mail_host
        },
        {
          name = "MAIL_PORT"
          value = var.mail_port
        },
        {
          name = "MAIL_USERNAME"
          value = var.mail_username
        },
        {
          name = "MAIL_PASSWORD"
          value = var.mail_password
        },
        {
          name = "MAIL_ENCRYPTION"
          value = var.mail_encryption
        },
        {
          name = "MAIL_FROM_ADDRESS"
          value = var.t_hp_mail_from_address
        },
        {
          name = "MAIL_FROM_NAME"
          value = var.mail_from_name
        },
        {
          name = "COGNITO_DOMAIN"
          value = var.cognito_domain
        },
        {
          name = "COGNITO_CLIENT_ID"
          value = var.cognito_client_id
        },
        {
          name = "COGNITO_CLIENT_SECRET"
          value = var.cognito_client_secret
        },
        {
          name = "COGNITO_USER_POOL_ID"
          value = var.cognito_user_pool_id
        },
        {
          name = "COGNITO_JWKS_URL"
          value = var.cognito_jwks_url
        },
        {
          name = "AWS_BUCKET_PHOTO_SHARE"
          value = var.aws_bucket_photo_share
        },
        {
          name = "SSO_T_SAMPLE_SITE_URL"
          value = var.t_sample_site_url
        },
        {
          name = "AWS_HP_STATIC_BUCKET"
          value = var.aws_hp_static_bucket
        },
        {
          name = "SSO_T_HP_SITE_URL"
          value = var.t_hp_site_url
        }
      ]
      secrets = [
        {
          name = "DB_HOST"
          valueFrom = "${var.rds_credentials_arn}:writer_host::"
        },
        {
          name = "DB_USERNAME"
          valueFrom = "${var.rds_credentials_arn}:username::"
        },
        {
          name = "DB_PASSWORD"
          valueFrom = "${var.rds_credentials_arn}:password::"
        },
        {
          name = "DB_NAME"
          valueFrom = "${var.rds_credentials_arn}:dbname::"
        },
        {
          name = "GOOGLE_CLIENT_ID"
          valueFrom = "${var.google_client_credential_arn}:client_id::"
        },
        {
          name = "GOOGLE_CLIENT_SECRET"
          valueFrom = "${var.google_client_credential_arn}:client_secret::"
        },
        {
          name = "GOOGLE_AUTH"
          valueFrom="${var.google_client_credential_arn}:google_auth::"
        },
        {
          name = "GOOGLE_REDIRECT_URI"
          valueFrom = "${var.google_client_credential_arn}:redirect_uri::"
        },
        {
          name = "SSO_JWT_SECRET"
          valueFrom = "${var.t_hp_sso_credentials_version_arn}:t_hp_sso_jwt_secret::"
        },
        {
          name = "REDIS_PASSWORD"
          valueFrom = "${var.redis_auth_token_secret_arn}:auth_token::"
        }
      ]
       healthCheck = {
        command     = ["CMD-SHELL", "curl -f http://localhost/healthcheck || exit 1"]
        interval    = 30
        timeout     = 5
        retries     = 3
        startPeriod = 0
      }
      managedAgents = {
        enabled = true
      }
      metadataOptions: {
        httpEndpoint: "enabled",
        httpPutResponseHopLimit: 2,
        httpTokens: "required"
      }
    },
    {
      name = "${var.environment}-t-hp-admin-nginx"
      image = "${var.t_hp_app_nginx_repository_url}:${var.t_hp_image_tag}"
      essential = true
      portMappings = [
        {
          containerPort = tonumber(var.ecs_container_port__nginx)
          hostPort      = tonumber(var.ecs_container_port__nginx)
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group" = "/ecs/${var.environment}-t-hp-admin-nginx-logs"
          "awslogs-region" = var.region
          "awslogs-stream-prefix" = "nginx"
        }
      }
      environment = [
        {
          name = "SERVER_NAME"
          value = var.t_hp_admin_server_name
        },
        {
          name = "CUSTOMER_DOMAIN"
          value = var.t_hp_customer_domain
        },
        {
          name = "ADMIN_DOMAIN"
          value = var.t_hp_admin_domain
        },
        {
          name = "APP_ENV"
          value = var.environment
        },
        {
          name = "APP_DEBUG"
          value = var.app_debug
        },
        {
          name = "APP_URL"
          value = var.t_hp_admin_url
        },
        {
          name = "UPSTREAM_HOST"
          value = "127.0.0.1"
        },
        {
          name = "BROADCAST_DRIVER"
          value = var.broadcast_driver
        },
        {
          name = "CACHE_DRIVER"
          value = var.cache_driver
        },
        {
          name = "QUEUE_CONNECTION"
          value = var.queue_connection
        },
        {
          name = "AWS_DEFAULT_REGION"
          value = var.region
        },
        {
          name = "AWS_SQS_QUEUE"
          value = var.t_hp_aws_sqs_queue_name
        },
        {
          name = "AWS_SQS_PREFIX"
          value = var.sqs_queue_prefix
        },
        {
          name = "SESSION_DOMAIN"
          value = var.t_hp_session_domain
        },
        {
          name = "SESSION_COOKIE"
          value = var.session_cookie
        },
        {
          name = "SESSION_SECURE_COOKIE"
          value = var.session_secure_cookie
        },
        {
          name = "REDIS_HOST"
          value = var.redis_host
        },
        {
          name = "REDIS_PORT"
          value = var.redis_port
        },
        {
          name = "MAIL_DRIVER"
          value = var.mail_driver
        },
        {
          name = "MAIL_MAILER",
          value = var.mail_mailer
        },
        {
          name = "MAIL_HOST"
          value = var.mail_host
        },
        {
          name = "MAIL_PORT"
          value = var.mail_port
        },
        {
          name = "MAIL_USERNAME"
          value = var.mail_username
        },
        {
          name = "MAIL_PASSWORD"
          value = var.mail_password
        },
        {
          name = "MAIL_ENCRYPTION"
          value = var.mail_encryption
        },
        {
          name = "MAIL_FROM_ADDRESS"
          value = var.t_hp_mail_from_address
        },
        {
          name = "MAIL_FROM_NAME"
          value = var.mail_from_name
        },
        {
          name = "COGNITO_DOMAIN"
          value = var.cognito_domain
        },
        {
          name = "COGNITO_CLIENT_ID"
          value = var.cognito_client_id
        },
        {
          name = "COGNITO_CLIENT_SECRET"
          value = var.cognito_client_secret
        },
        {
          name = "COGNITO_USER_POOL_ID"
          value = var.cognito_user_pool_id
        },
        {
          name = "COGNITO_JWKS_URL"
          value = var.cognito_jwks_url
        },
        {
          name = "AWS_BUCKET_PHOTO_SHARE"
          value = var.aws_bucket_photo_share
        },
        {
          name = "SSO_T_SAMPLE_SITE_URL"
          value = var.t_sample_site_url
        },
        {
          name = "AWS_HP_STATIC_BUCKET"
          value = var.aws_hp_static_bucket
        },
        {
          name = "SSO_T_HP_SITE_URL"
          value = var.t_hp_site_url
        }
      ]
      secrets = [
        {
          name = "DB_HOST"
          valueFrom = "${var.rds_credentials_arn}:writer_host::"
        },
        {
          name = "DB_USERNAME"
          valueFrom = "${var.rds_credentials_arn}:username::"
        },
        {
          name = "DB_PASSWORD"
          valueFrom = "${var.rds_credentials_arn}:password::"
        },
        {
          name = "DB_NAME"
          valueFrom = "${var.rds_credentials_arn}:dbname::"
        },
        {
          name = "GOOGLE_CLIENT_ID"
          valueFrom = "${var.google_client_credential_arn}:client_id::"
        },
        {
          name = "GOOGLE_CLIENT_SECRET"
          valueFrom = "${var.google_client_credential_arn}:client_secret::"
        },
        {
          name = "GOOGLE_AUTH"
          valueFrom="${var.google_client_credential_arn}:google_auth::"
        },
        {
          name = "GOOGLE_REDIRECT_URI"
          valueFrom = "${var.google_client_credential_arn}:redirect_uri::"
        },
        {
          name = "SSO_JWT_SECRET"
          valueFrom = "${var.t_hp_sso_credentials_version_arn}:t_hp_sso_jwt_secret::"
        },
        {
          name = "REDIS_PASSWORD"
          valueFrom = "${var.redis_auth_token_secret_arn}:auth_token::"
        }
      ]
      dependsOn = [
        {
          containerName = "${var.environment}-t-hp-admin-php"
          condition = "START"
        }
      ]
      managedAgents = {
        enabled = true
      }
      metadataOptions: {
        httpEndpoint: "enabled",
        httpPutResponseHopLimit: 2,
        httpTokens: "required"
      }
    }
  ])
}

// t-hp admin用のサービス
resource "aws_ecs_service" "t_hp_admin_service" {
  count = var.environment == "staging" ? 1 : 0
  name = "${var.environment}-t-hp-admin-service"
  cluster = aws_ecs_cluster.cluster.id
  task_definition = aws_ecs_task_definition.t_hp_admin_task[0].arn
  desired_count = var.ecs_service_desired_count__t_hp_admin_app
  launch_type = "FARGATE"
  enable_execute_command = true
  network_configuration {
    subnets = var.private_subnet_ids
    security_groups = [var.service_security_group__t_hp_admin_app]
    assign_public_ip = false
  }
  load_balancer {
    target_group_arn = var.t_hp_admin_target_group_arn
    container_name = "${var.environment}-t-hp-admin-nginx"
    container_port = tonumber(var.ecs_container_port__nginx)
  }
  service_registries {
    registry_arn = var.cloudmap_my_t_hp_app_service_arn
  }
  depends_on = [
    var.t_hp_admin_http_listener_arn,
    var.t_hp_admin_https_listener_arn,
    aws_ecs_task_definition.t_hp_admin_task,
  ]
  lifecycle {
    ignore_changes = [
      desired_count
    ]
  }
}

# t-hp front用のタスク定義
resource "aws_ecs_task_definition" "t_hp_front_task" {
  count = var.environment == "staging" ? 1 : 0
  family                   = "${var.environment}-t-hp-front"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.ecs_container_cpu__t_hp_front_app
  memory                   = var.ecs_container_memory__t_hp_front_app
  execution_role_arn       = var.ecs_task_execution_role_arn
  task_role_arn            = var.ecs_task_role_arn
  container_definitions    = jsonencode([
    {
      name = "${var.environment}-t-hp-front-php"
      image = "${var.t_hp_app_php_repository_url}:${var.t_hp_image_tag}"
      essential = true
      portMappings = [
        {
          containerPort = tonumber(var.ecs_container_port__php_build)
          hostPort      = tonumber(var.ecs_container_port__php_build)
        },
        {
          containerPort = tonumber(var.ecs_container_port__php_fpm)
          hostPort      = tonumber(var.ecs_container_port__php_fpm)
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group" = "/ecs/${var.environment}-t-hp-front-php-logs"
          "awslogs-region" = var.region
          "awslogs-stream-prefix" = "php"
        }
      }
      environment = [
        {
          name = "SERVER_NAME"
          value = var.t_hp_front_server_name
        },
        {
          name = "CUSTOMER_DOMAIN"
          value = var.t_hp_customer_domain
        },
        {
          name = "ADMIN_DOMAIN"
          value = var.t_hp_admin_domain
        },
        {
          name = "APP_ENV"
          value = var.environment
        },
        {
          name = "APP_DEBUG"
          value = var.app_debug
        },
        {
          name = "APP_URL"
          value = var.t_hp_admin_url
        },
        {
          name = "UPSTREAM_HOST"
          value = "127.0.0.1"
        },
        {
          name = "BROADCAST_DRIVER"
          value = var.broadcast_driver
        },
        {
          name = "CACHE_DRIVER"
          value = var.t_hp_cache_driver
        },
        {
          name = "QUEUE_CONNECTION"
          value = var.queue_connection
        },
        {
          name = "AWS_DEFAULT_REGION"
          value = var.region
        },
        {
          name = "AWS_SQS_QUEUE"
          value = var.t_hp_aws_sqs_queue_name
        },
        {
          name = "AWS_SQS_PREFIX"
          value = var.sqs_queue_prefix
        },
        {
          name = "SESSION_DOMAIN"
          value = var.t_hp_session_domain
        },
        {
          name = "SESSION_COOKIE"
          value = var.session_cookie
        },
        {
          name = "SESSION_SECURE_COOKIE"
          value = var.session_secure_cookie
        },
        {
          name = "REDIS_HOST"
          value = var.redis_host
        },
        {
          name = "REDIS_PORT"
          value = var.redis_port
        },
        {
          name = "MAIL_DRIVER"
          value = var.mail_driver
        },
        {
          name = "MAIL_MAILER",
          value = var.mail_mailer
        },
        {
          name = "MAIL_HOST"
          value = var.mail_host
        },
        {
          name = "MAIL_PORT"
          value = var.mail_port
        },
        {
          name = "MAIL_USERNAME"
          value = var.mail_username
        },
        {
          name = "MAIL_PASSWORD"
          value = var.mail_password
        },
        {
          name = "MAIL_ENCRYPTION"
          value = var.mail_encryption
        },
        {
          name = "MAIL_FROM_ADDRESS"
          value = var.mail_from_address
        },
        {
          name = "MAIL_FROM_NAME"
          value = var.t_hp_mail_from_address
        },
        {
          name = "COGNITO_DOMAIN"
          value = var.cognito_domain
        },
        {
          name = "COGNITO_CLIENT_ID"
          value = var.cognito_client_id
        },
        {
          name = "COGNITO_CLIENT_SECRET"
          value = var.cognito_client_secret
        },
        {
          name = "COGNITO_USER_POOL_ID"
          value = var.cognito_user_pool_id
        },
        {
          name = "COGNITO_JWKS_URL"
          value = var.cognito_jwks_url
        },
        {
          name = "AWS_BUCKET_PHOTO_SHARE"
          value = var.aws_bucket_photo_share
        },
        {
          name = "SSO_T_SAMPLE_SITE_URL"
          value = var.t_sample_site_url
        },
        {
          name = "AWS_HP_STATIC_BUCKET"
          value = var.aws_hp_static_bucket
        },
        {
          name = "SSO_T_HP_SITE_URL"
          value = var.t_hp_site_url
        }
      ]
      secrets = [
        {
          name = "DB_HOST"
          valueFrom = "${var.rds_credentials_arn}:writer_host::"
        },
        {
          name = "DB_USERNAME"
          valueFrom = "${var.rds_credentials_arn}:username::"
        },
        {
          name = "DB_PASSWORD"
          valueFrom = "${var.rds_credentials_arn}:password::"
        },
        {
          name = "DB_NAME"
          valueFrom = "${var.rds_credentials_arn}:dbname::"
        },
        {
          name = "GOOGLE_CLIENT_ID"
          valueFrom = "${var.google_client_credential_arn}:client_id::"
        },
        {
          name = "GOOGLE_CLIENT_SECRET"
          valueFrom = "${var.google_client_credential_arn}:client_secret::"
        },
        {
          name = "GOOGLE_AUTH"
          valueFrom="${var.google_client_credential_arn}:google_auth::"
        },
        {
          name = "GOOGLE_REDIRECT_URI"
          valueFrom = "${var.google_client_credential_arn}:redirect_uri::"
        },
        {
          name = "SSO_JWT_SECRET"
          valueFrom = "${var.t_hp_sso_credentials_version_arn}:t_hp_sso_jwt_secret::"
        },
        {
          name = "REDIS_PASSWORD"
          valueFrom = "${var.redis_auth_token_secret_arn}:auth_token::"
        }
      ]
       healthCheck = {
        command     = ["CMD-SHELL", "curl -f http://localhost/healthcheck || exit 1"]
        interval    = 30
        timeout     = 5
        retries     = 3
        startPeriod = 0
      }
      managedAgents = {
        enabled = true
      }
      metadataOptions: {
        httpEndpoint: "enabled",
        httpPutResponseHopLimit: 2,
        httpTokens: "required"
      }
    },
    {
      name = "${var.environment}-t-hp-front-nginx"
      image = "${var.t_hp_app_nginx_repository_url}:${var.t_hp_image_tag}"
      essential = true
      portMappings = [
        {
          containerPort = tonumber(var.ecs_container_port__nginx)
          hostPort      = tonumber(var.ecs_container_port__nginx)
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group" = "/ecs/${var.environment}-t-hp-front-nginx-logs"
          "awslogs-region" = var.region
          "awslogs-stream-prefix" = "nginx"
        }
      }
      environment = [
        {
          name = "SERVER_NAME"
          value = var.t_hp_front_server_name
        },
        {
          name = "CUSTOMER_DOMAIN"
          value = var.t_hp_customer_domain
        },
        {
          name = "ADMIN_DOMAIN"
          value = var.t_hp_admin_domain
        },
        {
          name = "APP_ENV"
          value = var.environment
        },
        {
          name = "APP_DEBUG"
          value = var.app_debug
        },
        {
          name = "APP_URL"
          value = var.t_hp_front_url
        },
        {
          name = "UPSTREAM_HOST"
          value = "127.0.0.1"
        },
        {
          name = "BROADCAST_DRIVER"
          value = var.broadcast_driver
        },
        {
          name = "CACHE_DRIVER"
          value = var.t_hp_cache_driver
        },
        {
          name = "QUEUE_CONNECTION"
          value = var.queue_connection
        },
        {
          name = "AWS_DEFAULT_REGION"
          value = var.region
        },
        {
          name = "AWS_SQS_QUEUE"
          value = var.t_hp_aws_sqs_queue_name
        },
        {
          name = "AWS_SQS_PREFIX"
          value = var.sqs_queue_prefix
        },
        {
          name = "SESSION_DOMAIN"
          value = var.t_hp_session_domain
        },
        {
          name = "SESSION_COOKIE"
          value = var.session_cookie
        },
        {
          name = "SESSION_SECURE_COOKIE"
          value = var.session_secure_cookie
        },
        {
          name = "REDIS_HOST"
          value = var.redis_host
        },
        {
          name = "REDIS_PORT"
          value = var.redis_port
        },
        {
          name = "MAIL_DRIVER"
          value = var.mail_driver
        },
        {
          name = "MAIL_MAILER",
          value = var.mail_mailer
        },
        {
          name = "MAIL_HOST"
          value = var.mail_host
        },
        {
          name = "MAIL_PORT"
          value = var.mail_port
        },
        {
          name = "MAIL_USERNAME"
          value = var.mail_username
        },
        {
          name = "MAIL_PASSWORD"
          value = var.mail_password
        },
        {
          name = "MAIL_ENCRYPTION"
          value = var.mail_encryption
        },
        {
          name = "MAIL_FROM_ADDRESS"
          value = var.t_hp_mail_from_address
        },
        {
          name = "MAIL_FROM_NAME"
          value = var.mail_from_name
        },
        {
          name = "COGNITO_DOMAIN"
          value = var.cognito_domain
        },
        {
          name = "COGNITO_CLIENT_ID"
          value = var.cognito_client_id
        },
        {
          name = "COGNITO_CLIENT_SECRET"
          value = var.cognito_client_secret
        },
        {
          name = "COGNITO_USER_POOL_ID"
          value = var.cognito_user_pool_id
        },
        {
          name = "COGNITO_JWKS_URL"
          value = var.cognito_jwks_url
        },
        {
          name = "AWS_BUCKET_PHOTO_SHARE"
          value = var.aws_bucket_photo_share
        },
        {
          name = "SSO_T_SAMPLE_SITE_URL"
          value = var.t_sample_site_url
        },
        {
          name = "AWS_HP_STATIC_BUCKET"
          value = var.aws_hp_static_bucket
        },
        {
          name = "SSO_T_HP_SITE_URL"
          value = var.t_hp_site_url
        }
      ]
      secrets = [
        {
          name = "DB_HOST"
          valueFrom = "${var.rds_credentials_arn}:writer_host::"
        },
        {
          name = "DB_USERNAME"
          valueFrom = "${var.rds_credentials_arn}:username::"
        },
        {
          name = "DB_PASSWORD"
          valueFrom = "${var.rds_credentials_arn}:password::"
        },
        {
          name = "DB_NAME"
          valueFrom = "${var.rds_credentials_arn}:dbname::"
        },
        {
          name = "GOOGLE_CLIENT_ID"
          valueFrom = "${var.google_client_credential_arn}:client_id::"
        },
        {
          name = "GOOGLE_CLIENT_SECRET"
          valueFrom = "${var.google_client_credential_arn}:client_secret::"
        },
        {
          name = "GOOGLE_AUTH"
          valueFrom="${var.google_client_credential_arn}:google_auth::"
        },
        {
          name = "GOOGLE_REDIRECT_URI"
          valueFrom = "${var.google_client_credential_arn}:redirect_uri::"
        },
        {
          name = "SSO_JWT_SECRET"
          valueFrom = "${var.t_hp_sso_credentials_version_arn}:t_hp_sso_jwt_secret::"
        },
        {
          name = "REDIS_PASSWORD"
          valueFrom = "${var.redis_auth_token_secret_arn}:auth_token::"
        }
      ]
      dependsOn = [
        {
          containerName = "${var.environment}-t-hp-front-php"
          condition = "START"
        }
      ]
      managedAgents = {
        enabled = true
      }
      metadataOptions: {
        httpEndpoint: "enabled",
        httpPutResponseHopLimit: 2,
        httpTokens: "required"
      }
    }
  ])
}

// t-hp front用のサービス
resource "aws_ecs_service" "t_hp_front_service" {
  count = var.environment == "staging" ? 1 : 0
  name = "${var.environment}-t-hp-front-service"
  cluster = aws_ecs_cluster.cluster.id
  task_definition = aws_ecs_task_definition.t_hp_front_task[0].arn
  desired_count = var.ecs_service_desired_count__t_hp_front_app
  launch_type = "FARGATE"
  enable_execute_command = true
  network_configuration {
    subnets = var.private_subnet_ids
    security_groups = [var.service_security_group__t_hp_front_app]
    assign_public_ip = false
  }
  load_balancer {
    target_group_arn = var.t_hp_front_target_group_arn
    container_name = "${var.environment}-t-hp-front-nginx"
    container_port = tonumber(var.ecs_container_port__nginx)
  }
  service_registries {
    registry_arn = var.cloudmap_my_t_hp_app_service_arn
  }
  depends_on = [
    var.t_hp_front_http_listener_arn,
    var.t_hp_front_https_listener_arn,
    aws_ecs_task_definition.t_hp_front_task,
  ]
  lifecycle {
    ignore_changes = [
      desired_count
    ]
  }
}
