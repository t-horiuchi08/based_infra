// t-sample専用
// route53のホストゾーンの取得
data "aws_route53_zone" "t_sample_zone" {
  name = var.t_sample_domain_name
}
// t-pocket専用
data "aws_route53_zone" "t_pocket_zone" {
  name = var.t_pocket_domain_name
}

// apiドメイン名を指定して証明書を作成
resource "aws_acm_certificate" "t_sample_api_cert" {
  domain_name = "api.${var.t_sample_domain_name}"
  validation_method = "DNS"
  subject_alternative_names = [
    "*.api.${var.t_sample_domain_name}",
  ]

  tags = {
    Name = "api-${var.t_sample_domain_name}"
  }
  lifecycle {
    create_before_destroy = true
  }
}
// apiドメイン検証用のレコードを作成
resource "aws_route53_record" "t_sample_api_cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.t_sample_api_cert.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }
  zone_id = var.t_sample_zone_zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.record]
  allow_overwrite = var.is_overwrite
}
// apiドメイン検証
resource "aws_acm_certificate_validation" "t_sample_api_cert_validation" {
  certificate_arn         = aws_acm_certificate.t_sample_api_cert.arn
  validation_record_fqdns = [for record in aws_route53_record.t_sample_api_cert_validation : record.fqdn]
}

# adminのapiドメイン名を指定して証明書を作成
resource "aws_acm_certificate" "t_sample_api_admin_cert" {
  domain_name = "admin.api.${var.t_sample_domain_name}"
  validation_method = "DNS"
  subject_alternative_names = [
    "*.admin.api.${var.t_sample_domain_name}",
  ]

  tags = {
    Name = "admin-api--${var.t_sample_domain_name}"
  }
  lifecycle {
    create_before_destroy = true
  }
}
// adminのapiドメイン検証用のレコードを作成
resource "aws_route53_record" "t_sample_api_admin_cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.t_sample_api_admin_cert.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }
  zone_id = var.t_sample_zone_zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.record]
  allow_overwrite = var.is_overwrite
}
// adminのapiドメイン検証
resource "aws_acm_certificate_validation" "t_sample_api_admin_cert_validation" {
  certificate_arn         = aws_acm_certificate.t_sample_api_admin_cert.arn
  validation_record_fqdns = [for record in aws_route53_record.t_sample_api_admin_cert_validation : record.fqdn]
}

// adminのドメイン名を指定して証明書を作成
resource "aws_acm_certificate" "t_sample_admin_cert" {
  domain_name = "admin.${var.t_sample_domain_name}"
  validation_method = "DNS"
  subject_alternative_names = [
    "*.admin.${var.t_sample_domain_name}",
  ]

  tags = {
    Name = "admin-${var.t_sample_domain_name}"
  }
  lifecycle {
    create_before_destroy = true
  }
}
// adminのドメイン検証用のレコードを作成
resource "aws_route53_record" "t_sample_admin_cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.t_sample_admin_cert.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }
  zone_id = var.t_sample_zone_zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.record]
  allow_overwrite = var.is_overwrite
}
// adminのドメイン検証
resource "aws_acm_certificate_validation" "t_sample_admin_cert_validation" {
  certificate_arn         = aws_acm_certificate.t_sample_admin_cert.arn
  validation_record_fqdns = [for record in aws_route53_record.t_sample_admin_cert_validation : record.fqdn]
}

// アプリのドメイン名を指定して証明書を作成
resource "aws_acm_certificate" "t_sample_app_cert" {
  domain_name = var.t_sample_domain_name
  validation_method = "DNS"
  subject_alternative_names = ["*.${var.t_sample_domain_name}"]

  tags = {
    Name = var.t_sample_domain_name
  }
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "t_sample_app_cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.t_sample_app_cert.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  zone_id = var.t_sample_zone_zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.record]
  allow_overwrite = var.is_overwrite
}

resource "aws_acm_certificate_validation" "t_sample_app_cert_validation" {
  certificate_arn         = aws_acm_certificate.t_sample_app_cert.arn
  validation_record_fqdns = [for record in aws_route53_record.t_sample_app_cert_validation : record.fqdn]
}

/**
t-pocket専用
*/
resource "aws_acm_certificate" "t_pocket_app_cert" {
  # 検証環境のみ証明書を作成
  count = var.environment == "staging" ? 1 : 0
  
  domain_name = var.t_pocket_domain_name
  validation_method = "DNS"
  subject_alternative_names = ["*.${var.t_pocket_domain_name}"] 

  tags = {
    Name = var.t_pocket_domain_name
  }
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "t_pocket_app_cert_validation" {
  # 検証環境のみDNSレコードを作成
  for_each = var.environment == "staging" ? {
    for dvo in aws_acm_certificate.t_pocket_app_cert[0].domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  } : {}

  zone_id = var.t_pocket_zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.record]
  allow_overwrite = var.is_overwrite
}

resource "aws_acm_certificate_validation" "t_pocket_app_cert_validation" {
  # 検証環境のみ検証を実行
  count = var.environment == "staging" ? 1 : 0
  
  certificate_arn         = aws_acm_certificate.t_pocket_app_cert[0].arn
  validation_record_fqdns = [for record in aws_route53_record.t_pocket_app_cert_validation : record.fqdn]
}

/**
t-hp front専用
*/
// t-hp frontのドメイン名を指定して証明書を作成
resource "aws_acm_certificate" "t_hp_front_cert" {
  # 検証環境のみ証明書を作成
  count = var.environment == "staging" ? 1 : 0

  domain_name = "${var.t_hp_domain_name}"
  validation_method = "DNS"
  subject_alternative_names = [
    "*.${var.t_hp_domain_name}"
  ]

  tags = {
    Name = "${var.t_hp_domain_name}"
  }
  lifecycle {
    create_before_destroy = true
  }
}

# DNS検証はクライアント側で手動実施
# resource "aws_acm_certificate_validation" "t_hp_front_cert_validation" {
#   # 削除: クライアントのDNS設定待ちでデプロイがブロックされるため
# }

// t-hp adminのドメイン名を指定して証明書を作成
resource "aws_acm_certificate" "t_hp_admin_cert" {
  # 検証環境のみ証明書を作成
  count = var.environment == "staging" ? 1 : 0

  domain_name = "admin.${var.t_hp_domain_name}"
  validation_method = "DNS"
  subject_alternative_names = [
    "*.admin.${var.t_hp_domain_name}"
  ]

  tags = {
    Name = "admin-${var.t_hp_domain_name}"
  }
  lifecycle {
    create_before_destroy = true
  }
}

# DNS検証はクライアント側で手動実施  
# resource "aws_acm_certificate_validation" "t_hp_admin_cert_validation" {
#   # 削除: クライアントのDNS設定待ちでデプロイがブロックされるため
# }

// t-hp cdnのドメイン名を指定して証明書を作成
resource "aws_acm_certificate" "t_hp_cdn_cert" {
  count = var.environment == "staging" ? 1 : 0

  domain_name = "cdn.${var.t_hp_domain_name}"
  validation_method = "DNS"
  subject_alternative_names = [
    "*.cdn.${var.t_hp_domain_name}"
  ]

  tags = {
    Name = "cdn-${var.t_hp_domain_name}"
  }
  lifecycle {
    create_before_destroy = true
  }
}