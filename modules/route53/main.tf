// t-sampleのゾーンを作成
resource "aws_route53_zone" "t_sample_zone" {
  name = var.t_sample_domain_name
  tags = {
    Name = var.t_sample_domain_name
  }
}

// 管理側のRoute 53レコードを作成
resource "aws_route53_record" "admin_record" {
  zone_id = aws_route53_zone.t_sample_zone.zone_id
  name    = var.environment == "staging" ? "${var.environment}.admin.${var.t_sample_domain_name}" : "admin.${var.t_sample_domain_name}"
  type    = "A"

  alias {
    name                   = "dualstack.${var.ecs_alb_dns_name}"
    zone_id                = var.ecs_alb_zone_id
    evaluate_target_health = true
  }
}

// 顧客側のRoute 53レコードを作成
resource "aws_route53_record" "customer_record" {
  zone_id = aws_route53_zone.t_sample_zone.zone_id
  name    = var.environment == "staging" ? "${var.environment}.${var.t_sample_domain_name}" : var.t_sample_domain_name
  type    = "A"

  alias {
    name                   = "dualstack.${var.ecs_alb_dns_name}"
    zone_id                = var.ecs_alb_zone_id
    evaluate_target_health = true
  }
}
// 管理側APIのRoute 53レコードを作成
resource "aws_route53_record" "admin_api_record" {
  zone_id = aws_route53_zone.t_sample_zone.zone_id
  name    =  var.environment == "staging" ? "${var.environment}.admin.api.${var.t_sample_domain_name}" : "admin.api.${var.t_sample_domain_name}"
  type    = "A"

  alias {
    name                   = "dualstack.${var.ecs_alb_dns_name}"
    zone_id                = var.ecs_alb_zone_id
    evaluate_target_health = true
  }
}
// 顧客側APIのRoute 53レコードを作成
resource "aws_route53_record" "customer_api_record" {
  zone_id = aws_route53_zone.t_sample_zone.zone_id
  name    = var.environment == "staging" ? "${var.environment}.api.${var.t_sample_domain_name}" : "api.${var.t_sample_domain_name}"
  type    = "A"

  alias {
    name                   = "dualstack.${var.ecs_alb_dns_name}"
    zone_id                = var.ecs_alb_zone_id
    evaluate_target_health = true
  }
}

/**
  t-pocketのゾーンを作成
  */
resource "aws_route53_zone" "t_pocket_zone" {
  count = var.environment == "staging" ? 1 : 0
  name = var.t_pocket_domain_name
  tags = {
    Name = var.t_pocket_domain_name
  }
}

// 環境に応じたゾーンIDの参照方法を切り替えるローカル変数
locals {
  t_pocket_zone_id = var.environment == "staging" ? aws_route53_zone.t_pocket_zone[0].id : var.existing_t_pocket_zone_id
}

// 管理側のRoute 53レコードを作成
resource "aws_route53_record" "t_pocket_record" {
  zone_id = local.t_pocket_zone_id
  name    = var.environment == "staging" ? "${var.environment}.${var.t_pocket_domain_name}" : var.t_pocket_domain_name
  type    = "A"

  alias {
    name                   = "dualstack.${var.ecs_alb_dns_name}"
    zone_id                = var.ecs_alb_zone_id
    evaluate_target_health = true
  }
}