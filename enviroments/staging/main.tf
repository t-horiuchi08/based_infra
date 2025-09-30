terraform {
  cloud {
    organization = "vv-tajima"

    workspaces {
      name = "staging-t-sample"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# CloudFront WAF用のus-east-1プロバイダーを追加
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

// VPCのモジュールを呼び出す
module "vpc" {
  source = "../../modules/vpc"
  environment = var.environment
  region = var.region
  vpc_id = var.vpc_id
  vpc_cidr = var.vpc_cidr
  vpc_name = var.vpc_name
  public_subnet_ids = var.public_subnet_ids
  public_subnet_names = var.public_subnet_names
  public_route_table_ids = var.public_route_table_ids
  public_route_table_names = var.public_route_table_names
  igw_id = var.igw_id
  igw_name = var.igw_name
  public_subnet_cidrs = var.public_subnet_cidrs
  public_subnet_azs = var.public_subnet_azs
  public_subnet_map_public_ip_on_launch = var.public_subnet_map_public_ip_on_launch
  private_subnet_cidrs = var.private_subnet_cidrs
  private_route_table_names = var.private_route_table_names
  nat_instance_primary_network_interface_id = module.ec2.nat_instance_primary_network_interface_id
}
// セキュリティグループのモジュールを呼び出す
module "sg" {
  source = "../../modules/sg"

  environment = var.environment
  vpc_name = var.vpc_name
  alb_name = var.alb_name
  ecs_app_sg_name = var.ecs_app_sg_name
  ecs_batch_sg_name = var.ecs_batch_sg_name
  batch_security_group_ingress_cidrs = var.batch_security_group_ingress_cidrs
  rds_name = var.rds_name
  ecs_container_port__nginx = var.ecs_container_port__nginx
  ecs_container_port__php_build = var.ecs_container_port__php_build
  ecs_container_port__php_fpm = var.ecs_container_port__php_fpm
  private_subnet_cidrs = module.vpc.private_subnet_cidrs
}
// EC2のモジュールを呼び出す
module "ec2" {
  source = "../../modules/ec2"
  environment = var.environment
  nat_instance_sg_id = module.sg.nat_security_group_id
  public_subnet_id   = module.vpc.public_subnet_ids[0]
  public_key = var.public_key
  nlb_eip_az_a_id = module.alb.nlb_eip_az_a_id
  nlb_eip_az_c_id = var.nlb_eip_az_c_id
}
// route53のモジュールを呼び出す
module "route53" {
  source = "../../modules/route53"
  environment = var.environment
  domain_name = var.domain_name
  ecs_app_alb_name = var.ecs_app_alb_name
  app_name = var.app_name
  t_sample_domain_name = var.t_sample_domain_name
  ecs_alb_dns_name = module.alb.ecs_alb_dns_name
  ecs_alb_zone_id  = module.alb.ecs_alb_zone_id
  // t-pocketのゾーンを作成
  t_pocket_domain_name = var.t_pocket_domain_name
}
// acmのモジュールを呼び出す
module "acm" {
  source = "../../modules/acm"
  environment = var.environment
  domain_name = var.domain_name
  app_name = var.app_name
  is_overwrite = var.is_overwrite
  t_sample_domain_name = var.t_sample_domain_name
  t_sample_zone_zone_id = module.route53.t_sample_zone_id
  t_pocket_domain_name = var.t_pocket_domain_name
  t_pocket_zone_id = module.route53.t_pocket_zone_id
  // t-hp用
  t_hp_domain_name = var.t_hp_domain_name
  enable_https = var.enable_https
  deploy_flg = var.deploy_flg
}
// secrets managerのモジュールを呼び出す
module "secrets" {
  source = "../../modules/secrets"
  environment = var.environment
  db_name = var.db_name
  db_master_username = var.db_master_username
  db_master_password = var.db_master_password
  db_writer_host = var.db_writer_host
  db_reader_host = var.db_reader_host
  google_client_id = var.google_client_id
  google_client_secret = var.google_client_secret
  google_auth = var.google_auth
  google_redirect_uri = var.google_redirect_uri
  dmk_endpoint = var.dmk_endpoint
  dmk_api_user_id = var.dmk_api_user_id
  dmk_api_user_password = var.dmk_api_user_password
  t_hp_sso_jwt_secret = var.t_hp_sso_jwt_secret
  redis_auth_token = var.redis_auth_token
}
// RDSのモジュールを呼び出す
module "rds" {
  source = "../../modules/rds"
  environment = var.environment
  rds_credentials_arn              = module.secrets.rds_credentials_version_arn
  apply_immediately = var.apply_immediately
  deletion_protection = var.deletion_protection
  db_cluster_parameter_group_name = var.db_cluster_parameter_group_name
  db_instance_parameter_group_name = var.db_instance_parameter_group_name
  db_auto_minor_version_upgrade    = var.db_auto_minor_version_upgrade
  db_cluster_identifier            = var.db_cluster_identifier
  db_engine                        = var.db_engine
  db_engine_version                = var.db_engine_version
  db_name                          = var.db_name
  db_master_username               = jsondecode(module.secrets.rds_credentials_version_secret_string)["username"]
  db_master_password               = jsondecode(module.secrets.rds_credentials_version_secret_string)["password"]
  db_subnet_group_name             = var.db_subnet_group_name
  db_security_group_id             = [var.db_existing_security_group, module.sg.rds_security_group_id]
  db_instance_count                = var.db_instance_count
  db_primary_instance_identifier   = var.db_primary_instance_identifier
#   db_replica_instance_identifier   = var.db_replica_instance_identifier
  db_instance_class                = var.db_instance_class
  db_monitoring_interval           = var.db_monitoring_interval
  db_promotion_tier                = var.db_promotion_tier
  db_monitoring_role_arn         = var.db_monitoring_role_arn
  db_primary_instance_az         = var.db_primary_instance_az
  db_replica_instance_identifier = var.db_replica_instance_identifier
  kms_key_id                     = var.kms_key_id
}
// albのモジュールを呼び出す
module "alb" {
  source = "../../modules/alb"
  environment = var.environment
  vpc_id = module.vpc.vpc_id
  alb_security_group_id = module.sg.alb_security_group_id
  public_subnets = module.vpc.public_subnet_ids
  ecs_app_alb_name = var.ecs_app_alb_name
  t_sample_domain_name = var.t_sample_domain_name
  app_name = var.app_name
  # t-pocket用ドメイン名
  t_pocket_domain_name = var.t_pocket_domain_name
  # 7/13追加
  nlb_security_group_id = module.sg.nlb_security_group_id
  ecs_batch_nlb_name = var.ecs_batch_nlb_name
  ecs_container_port__nginx = var.ecs_container_port__nginx
  public_subnet_ids = module.vpc.public_subnet_ids
  enable_deletion_protection = var.enable_deletion_protection
  private_subnets = module.vpc.private_subnet_ids
  // t-hp用
  t_hp_front_acm_certificate_arn = module.acm.t_hp_front_acm_certificate_arn
  t_hp_admin_acm_certificate_arn = module.acm.t_hp_admin_acm_certificate_arn
  t_hp_front_alb_security_group_id = module.sg.t_hp_front_alb_security_group_id
  t_hp_admin_alb_security_group_id = module.sg.t_hp_admin_alb_security_group_id
  deploy_flg = var.deploy_flg
}
module "ecr" {
  source = "../../modules/ecr"
  environment = var.environment
  ecr_repo_name = var.ecr_repo_name
  t_pocket_ecr_repo_name = var.t_pocket_ecr_repo_name
}
// iamのモジュールを呼び出す
module "iam" {
  source = "../../modules/iam"
  environment = var.environment
  ecs_task_execution_name = var.ecs_task_execution_name
  ecs_task_name = var.ecs_task_name
  kms_decrypt_policy_name = var.kms_decrypt_policy_name
  batch_bucket    = module.s3.s3_bucket
  batch_bucket_id = module.s3.s3_bucket_id
  redis_auth_token_secret_arn = module.secrets.redis_auth_token_secret_arn
}
// cloudwatchのモジュールを呼び出す
module "cloudwatch" {
  source = "../../modules/cloudwatch"

  environment = var.environment
  ecs_cluster_name = var.ecs_cluster_name
}
// ECSのモジュールを呼び出す
module "ecs" {
  source = "../../modules/ecs"

  // 共通
  environment = var.environment
  ecs_app_alb_name = var.ecs_app_alb_name

  region = var.region
  ecs_cluster_name = var.ecs_cluster_name
  ecs_task_family = var.ecs_task_family
  ecs_container_port__nginx = tonumber(var.ecs_container_port__nginx)
  ecs_container_port__php_build = tonumber(var.ecs_container_port__php_build)
  ecs_container_port__php_fpm = tonumber(var.ecs_container_port__php_fpm)
  ecs_service_launch_type = var.ecs_service_launch_type

  // SQS設定
  sqs_queue_prefix = var.sqs_queue_prefix
  sqs_dead_letter_queue_url = module.sqs.sqs_dead_letter_queue_url
  aws_sqs_queue_name = module.sqs.sqs_queue_name

  // t-pocket SQS設定
  t_pocket_sqs_queue_url = module.sqs.t_pocket_sqs_queue_url
  t_pocket_sqs_dead_letter_queue_url = module.sqs.t_pocket_sqs_dead_letter_queue_url
  t_pocket_aws_sqs_queue_name = module.sqs.t_pocket_sqs_queue_name

  // app用
  ecs_container_cpu__app = var.ecs_container_cpu__app
  ecs_container_memory__app = var.ecs_container_memory__app
  # nginxコンテナの設定
  ecs_container_name__app_nginx = var.ecs_container_name__app_nginx
  app_nginx_repository_url = module.ecr.app_nginx_repository_url
  ecs_container_tag__app_nginx = var.ecs_container_tag__app_nginx
  # php-fpmコンテナの設定
  ecs_container_name__app_php = var.ecs_container_name__app_php
  app_php_repository_url = module.ecr.app_php_repository_url
  ecs_container_tag__app_php = var.ecs_container_tag__app_php
  ecs_service_name__app = var.ecs_service_name__app
  ecs_service_desired_count__app = var.ecs_service_desired_count__app
  private_subnet_ids = module.vpc.private_subnet_ids
  service_security_group__app = module.sg.ecs_app_security_group_id
  # ↓ここから修正対応↓
  alb_target_group_arn = module.alb.alb_target_group_arn
  // batch用
  ecs_container_cpu__batch = var.ecs_container_cpu__batch
  ecs_container_memory__batch = var.ecs_container_memory__batch
  // batchのnginxコンテナの設定
  ecs_container_name__batch_nginx = var.ecs_container_name__batch_nginx
  batch_nginx_repository_url = module.ecr.batch_nginx_repository_url
  ecs_container_tag__batch_nginx = var.ecs_container_tag__batch_nginx
  // batchのphp-fpmコンテナの設定
  ecs_container_name__batch_php = var.ecs_container_name__batch_php
  batch_php_repository_url = module.ecr.batch_php_repository_url
  ecs_container_tag__batch_php = var.ecs_container_tag__batch_php
  ecs_service_name__batch = var.ecs_service_name__batch
  ecs_service_desired_count__batch = var.ecs_service_desired_count__batch
  public_subnet_ids = module.vpc.public_subnet_ids
  service_security_group__batch = module.sg.ecs_batch_security_group_id
  // iamロール
  ecs_task_execution_role_arn = module.iam.ecs_task_execution_role_arn
  ecs_task_role_arn = module.iam.ecs_task_role_arn

  // secrets managerのクレデンシャル
  rds_credentials_arn = module.secrets.rds_credentials_version_arn

  app_name = var.app_name
  namespace_id = var.namespace_id

  server_name = var.server_name
  session_domain = var.session_domain
  admin_domain = var.admin_domain
  customer_domain = var.customer_domain
  customer_api_domain =  var.customer_api_domain
  admin_api_domain = var.admin_api_domain
  app_debug = var.app_debug
  app_url = var.app_url
  upstream_host = var.upstream_host
  broadcast_driver = var.broadcast_driver
  cache_driver = var.cache_driver
  queue_connection = var.queue_connection
  session_driver = var.session_driver
  session_lifetime = var.session_lifetime
  session_cookie = var.session_cookie
  session_secure_cookie = var.session_secure_cookie
  redis_host = module.elasticache.redis_endpoint
  redis_password = module.elasticache.redis_auth_token
  redis_port = tostring(module.elasticache.redis_port)
  mail_driver = var.mail_driver
  mail_mailer = var.mail_mailer
  mail_host = var.mail_host
  mail_port = var.mail_port
  mail_username = var.mail_username
  mail_password = var.mail_password
  mail_encryption = var.mail_encryption
  mail_from_address = var.mail_from_address
  mail_from_name = var.mail_from_name
  google_client_credential_arn = module.secrets.google_client_credentials_version_arn
  # 7/13追加
  image_tag = var.image_tag
  dmk_api_credentials_version_arn = module.secrets.dmk_api_credentials_version_arn
  # 10/23追加
  batch_bucket_name                                        = module.s3.s3_bucket
  sample_shipping_list_destination_mail_to_address         = var.sample_shipping_list_destination_mail_to_address
  stock_shipment_quantity_list_destination_mail_to_address = var.stock_shipment_quantity_list_destination_mail_to_address
  kenall_api_key                                           = var.kenall_api_key
  send_orders_to_dmk_chat_url = var.send_orders_to_dmk_chat_url
  merge_notification_space_url = var.merge_notification_space_url
  cognito_domain                                           = var.cognito_domain
  cognito_client_id                                        = var.cognito_client_id
  cognito_client_secret                                    = var.cognito_client_secret
  cognito_user_pool_id                                     = var.cognito_user_pool_id
  cognito_jwks_url                                         = var.cognito_jwks_url

  # t-pocket用の設定
  ecs_service_name__t_pocket_app = var.ecs_service_name__t_pocket_app
  ecs_service_desired_count__t_pocket = var.ecs_service_desired_count__t_pocket
  t_pocket_server_name = var.t_pocket_domain_name
  t_pocket_app_url = var.t_pocket_app_url
  t_pocket_session_domain = var.t_pocket_domain_name
  t_pocket_target_group_arn = module.alb.t_pocket_target_group_arn
  ecs_container_name__t_pocket_php = var.ecs_container_name__t_pocket_php
  t_pocket_php_repository_url = module.ecr.t_pocket_php_repository_url
  t_pocket_nginx_repository_url = module.ecr.t_pocket_nginx_repository_url
  t_pocket_image_tag = var.t_pocket_image_tag
  ecs_container_name__t_pocket_nginx = var.ecs_container_name__t_pocket_nginx
  t_pocket_namespace_id = var.t_pocket_namespace_id
  aws_bucket_photo_share = var.aws_bucket_photo_share
  // t-hp用
  deploy_flg = var.deploy_flg
  t_hp_app_php_repository_url = module.ecr.hp_app_php_repository_url
  t_hp_app_nginx_repository_url = module.ecr.hp_app_nginx_repository_url
  t_hp_image_tag = var.t_hp_image_tag
  ecs_container_cpu__t_hp_admin_app = var.ecs_container_cpu__t_hp_admin_app
  ecs_container_memory__t_hp_admin_app = var.ecs_container_memory__t_hp_admin_app
  t_hp_admin_server_name = var.t_hp_admin_server_name
  t_hp_customer_domain = var.t_hp_customer_domain
  t_hp_admin_domain = var.t_hp_admin_domain
  t_hp_aws_sqs_queue_name = module.sqs.t_hp_admin_sqs_queue_name
  t_hp_front_server_name = var.t_hp_front_server_name
  t_hp_admin_url = var.t_hp_admin_url
  ecs_service_desired_count__t_hp_admin_app = var.ecs_service_desired_count__t_hp_admin_app
  service_security_group__t_hp_admin_app = module.sg.t_hp_admin_ecs_security_group_id
  t_hp_admin_target_group_arn = module.alb.t_hp_admin_target_group_arn
  t_hp_admin_http_listener_arn = module.alb.t_hp_admin_http_listener_arn
  t_hp_admin_https_listener_arn = module.alb.t_hp_admin_https_listener_arn
  ecs_container_cpu__t_hp_front_app = var.ecs_container_cpu__t_hp_front_app
  ecs_container_memory__t_hp_front_app = var.ecs_container_memory__t_hp_front_app
  t_hp_front_url = var.t_hp_front_url
  ecs_service_desired_count__t_hp_front_app = var.ecs_service_desired_count__t_hp_front_app
  service_security_group__t_hp_front_app = module.sg.t_hp_front_ecs_security_group_id
  t_hp_front_target_group_arn = module.alb.t_hp_front_target_group_arn
  cloudmap_my_t_hp_app_service_arn = module.cloudmap.cloudmap_my_t_hp_app_service_arn
  t_hp_front_http_listener_arn = module.alb.t_hp_front_http_listener_arn
  t_hp_front_https_listener_arn = module.alb.t_hp_front_https_listener_arn
  t_hp_session_domain = var.t_hp_session_domain
  t_hp_mail_from_address = var.t_hp_mail_from_address
  t_sample_site_url = var.t_sample_site_url
  t_hp_site_url = var.t_hp_site_url
  aws_hp_static_bucket = module.s3.t_hp_static_bucket_name
  t_hp_sso_credentials_version_arn = module.secrets.t_hp_sso_credentials_version_arn
  t_hp_cache_driver = var.t_hp_cache_driver
  redis_auth_token_secret_arn = module.secrets.redis_auth_token_secret_arn
}
module "cloudmap" {
  source = "../../modules/cloudmap"

  vpc_name = var.vpc_name
  environment = var.environment
  app_name = var.app_name
  t_pocket_app_name = var.t_pocket_app_name
  ecs_service_name__app = var.ecs_service_name__app
  ecs_service_name__t_pocket_app = var.ecs_service_name__t_pocket_app
  // t-hp用
  t_hp_app_name = var.t_hp_app_name
}

module "s3" {
  source = "../../modules/s3"
  environment = var.environment
  enable_https = var.enable_https
  deploy_flg = var.deploy_flg
  t_hp_admin_domain = var.t_hp_admin_domain
  t_hp_front_server_name = var.t_hp_front_server_name
}

module "cloudfront" {
  source = "../../modules/cloudfront"
  environment = var.environment
  t_hp_domain_name = var.t_hp_domain_name
  enable_https = var.enable_https
  deploy_flg = var.deploy_flg
  t_hp_s3_bucket_domain_name = module.s3.t_hp_static_bucket_domain_name
  t_hp_s3_bucket_id = module.s3.t_hp_static_bucket_id
  t_hp_front_alb_dns_name = module.alb.t_hp_front_alb_dns_name
  cloudfront_web_acl_arn = module.waf.cloudfront_web_acl_arn
}


module "eventbridge" {
  source = "../../modules/eventbridge"
  environment                   = var.environment
  ecs_app_task_definition_arn   = module.ecs.ecs_task_definition_batch_arn
  eventbridge_ecs_role_arn      = module.iam.eventbridge_role_arn
  private_subnet_ids            = module.vpc.private_subnet_ids
  service_security_group__batch = module.sg.ecs_batch_security_group_id
  ecs_cluster_arn               = module.ecs.ecs_cluster_arn
  ecs_container_name__batch_php = var.ecs_container_name__batch_php
}

module "waf" {
  source = "../../modules/waf"
  environment = var.environment
  ecs_app_alb_arn = module.alb.alb_arn
  deploy_flg = var.deploy_flg
  t_hp_front_alb_arn = module.alb.t_hp_front_alb_arn
  t_hp_admin_alb_arn = module.alb.t_hp_admin_alb_arn

  # プロバイダーを渡す（これが重要！）
  providers = {
    aws.us_east_1 = aws.us_east_1
  }
}

// SQSのモジュールを呼び出す
module "sqs" {
  source = "../../modules/sqs"
  environment = var.environment
  region = var.region
}

// ElastiCacheのモジュールを呼び出す
module "elasticache" {
  source = "../../modules/elasticache"

  environment                      = var.environment
  private_subnet_ids               = module.vpc.private_subnet_ids
  redis_security_group_id          = module.sg.redis_security_group_id
  node_type                        = var.redis_node_type
  num_cache_clusters               = var.redis_num_cache_clusters
  redis_auth_token_secret_string   = module.secrets.redis_auth_token_secret_string
  snapshot_retention_limit         = var.redis_snapshot_retention_limit
  snapshot_window                  = var.redis_snapshot_window
  maintenance_window               = var.redis_maintenance_window
  automatic_failover_enabled       = var.redis_automatic_failover_enabled
  multi_az_enabled                 = var.redis_multi_az_enabled
  log_retention_days               = var.redis_log_retention_days
  alarm_actions                    = var.redis_alarm_actions
}

// Cognitoのモジュールを呼び出す
module "cognito" {
  source = "../../modules/congnito"

  environment        = var.environment
  region             = var.region
  user_pool_name     = var.user_pool_name
  client_name        = var.client_name
  domain_prefix      = var.domain_prefix

  // パスワードポリシー
  mfa_configuration        = "OFF"
  password_minimum_length  = var.password_minimum_length
  password_require_lowercase = var.password_require_lowercase
  password_require_numbers   = var.password_require_numbers
  password_require_symbols   = var.password_require_symbols
  password_require_uppercase = var.password_require_uppercase

  // Google SSOの設定
  google_client_id     = var.google_client_id
  google_client_secret = var.google_client_secret

  // コールバックURLとログアウトURL
  callback_urls = [
    var.google_redirect_uri,
    var.cognito_redirect_url,
    var.t_pocket_redirect_url,
    var.t_hp_admin_redirect_url,
    var.t_hp_customer_redirect_url,
    "http://localhost/admin/login/cognito/callback",
    "http://localhost/login/cognito/callback",
    "http://localhost/customer/login/cognito/callback",
  ]
  logout_urls = [
    "https://${var.admin_domain}/login",
    "https://${var.environment}.${var.t_pocket_domain_name}/login",
    "https://${var.t_hp_admin_domain}/login",
    "https://${var.environment}.${var.t_hp_admin_domain}/login",
    "https://${var.t_hp_customer_domain}/login",
    "https://${var.environment}.${var.t_hp_customer_domain}/login",
    "http://localhost/admin/login",
    "http://localhost/login",
    "http://localhost/customer/login",
  ]

  // トークンの有効期間
  access_token_validity_minutes = var.access_token_validity_minutes
  id_token_validity_minutes     = var.id_token_validity_minutes
  refresh_token_validity_days   = var.refresh_token_validity_days
}
