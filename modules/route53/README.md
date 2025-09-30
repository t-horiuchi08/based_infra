# AWS Route 53 Module

このモジュールは、AWS Route 53を使用してDNS管理とドメインルーティングを行うためのTerraformモジュールです。
t-hpサービス、t-sampleサービス、t-pocketサービスの複数ドメインの統合DNS管理を想定して設計されています。

## 機能

- 複数ドメインの統合ホストゾーン管理
- ALB連携による自動エイリアス設定
- 環境別サブドメイン管理
- 管理者・顧客向け分離されたエンドポイント
- API専用エンドポイント管理
- ヘルスチェック連携

## アーキテクチャ

### DNS管理構成
```
┌───────────────────────────────────────────────────────────────┐
│                    Route 53 Hosted Zones                      │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │              t-sample.com Zone                           │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │                DNS Records                          │ │ │
│  │  │                                                     │ │ │
│  │  │ • t-sample.com              → ALB (Customer)        │ │ │
│  │  │ • admin.t-sample.com        → ALB (Admin)           │ │ │
│  │  │ • api.t-sample.com          → ALB (Customer API)    │ │ │
│  │  │ • admin.api.t-sample.com    → ALB (Admin API)       │ │ │
│  │  │                                                     │ │ │
│  │  │ Staging:                                            │ │ │
│  │  │ • staging.t-sample.com      → ALB                   │ │ │
│  │  │ • staging.admin.t-sample.com → ALB                  │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │              t-pocket.com Zone                           │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │                DNS Records                          │ │ │
│  │  │                                                     │ │ │
│  │  │ Production: Existing Zone (External Management)     │ │ │
│  │  │ Staging:                                            │ │ │
│  │  │ • staging.t-pocket.com      → ALB                   │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
└───────────────────────────────────────────────────────────────┘
                                │
                                ▼ ALIAS Records
┌───────────────────────────────────────────────────────────────┐
│                Application Load Balancer                      │
│  ┌─────────────────────────────────────────────────────────┐  │
│  │                  ALB Configuration                      │  │
│  │                                                         │  │
│  │  DNS Name: dualstack.alb-123456789.ap-northeast-1...    │  │
│  │  Zone ID: Z14GRHDCWA56QT                                │  │
│  │  Health Check: Enabled                                  │  │
│  └─────────────────────────────────────────────────────────┘  │
└───────────────────────────────────────────────────────────────┘
```

## 使用方法

### 基本的な使用例

#### Production環境
```hcl
module "route53" {
  source = "../../modules/route53"

  environment = "production"
  
  # t-sample設定
  t_sample_domain_name     = "t-sample.com"
  app_name                 = "t-sample"
  
  # t-pocket設定
  t_pocket_domain_name     = "t-pocket.com"
  existing_t_pocket_zone_id = "Z1234567890ABC"  # 既存ゾーン
  
  # ALB設定
  ecs_alb_dns_name = module.alb.dns_name
  ecs_alb_zone_id  = module.alb.zone_id
  
  # 下位互換性
  domain_name        = "t-sample.com"
  ecs_app_alb_name   = "production-alb"
}
```

#### Staging環境
```hcl
module "route53" {
  source = "../../modules/route53"

  environment = "staging"
  
  # t-sample設定
  t_sample_domain_name     = "t-sample.com"
  app_name                 = "t-sample"
  
  # t-pocket設定（新規作成）
  t_pocket_domain_name     = "t-pocket.com"
  
  # ALB設定
  ecs_alb_dns_name = module.alb.dns_name
  ecs_alb_zone_id  = module.alb.zone_id
  
  # 下位互換性
  domain_name        = "t-sample.com"
  ecs_app_alb_name   = "staging-alb"
}
```

### カスタムレコード追加例
```hcl
# 追加のサブドメイン設定
resource "aws_route53_record" "custom_subdomain" {
  zone_id = module.route53.t_sample_zone_id
  name    = "blog.${var.t_sample_domain_name}"
  type    = "CNAME"
  ttl     = 300
  records = ["blog-service.example.com"]
}

# MXレコード（メール設定）
resource "aws_route53_record" "mx_record" {
  zone_id = module.route53.t_sample_zone_id
  name    = var.t_sample_domain_name
  type    = "MX"
  ttl     = 300
  records = [
    "10 mail.${var.t_sample_domain_name}",
    "20 mail2.${var.t_sample_domain_name}"
  ]
}
```

## 入力変数

| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `environment` | string | - | 環境名（staging, production） |
| `t_sample_domain_name` | string | - | t-sampleドメイン名 |
| `t_pocket_domain_name` | string | - | t-pocketドメイン名 |
| `existing_t_pocket_zone_id` | string | `""` | 既存t-pocketゾーンID（production用） |
| `ecs_alb_dns_name` | string | - | ALB DNS名 |
| `ecs_alb_zone_id` | string | - | ALB ゾーンID |
| `domain_name` | string | - | メインドメイン名（下位互換性） |
| `ecs_app_alb_name` | string | - | ALB名（下位互換性） |
| `app_name` | string | - | アプリケーション名 |

## 出力値

| 出力名 | 説明 |
|--------|------|
| `t-sample-domain-ns` | t-sampleドメインのネームサーバー |
| `t_sample_zone_id` | t-sample Route 53 ゾーンID |
| `t_pocket_zone_id` | t-pocket Route 53 ゾーンID |

## セキュリティ機能

### DNS セキュリティ
- **DNSSEC対応**: セキュアなDNS解決（オプション）
- **ヘルスチェック連携**: 異常時の自動切り替え
- **プライベートゾーン**: 内部DNS管理

### アクセス制御
```hcl
# Route 53 アクセス制御例
data "aws_iam_policy_document" "route53_policy" {
  statement {
    effect = "Allow"
    actions = [
      "route53:ChangeResourceRecordSets",
      "route53:GetChange",
      "route53:GetHostedZone",
      "route53:ListResourceRecordSets"
    ]
    resources = [
      module.route53.t_sample_zone_arn,
      "arn:aws:route53:::change/*"
    ]
  }
}
```

## 監視・アラート

### ヘルスチェック設定
```hcl
resource "aws_route53_health_check" "primary" {
  fqdn                            = "api.${var.t_sample_domain_name}"
  port                            = 443
  type                            = "HTTPS"
  resource_path                   = "/health"
  failure_threshold               = "3"
  request_interval                = "30"
  
  tags = {
    Name = "${var.environment}-primary-health-check"
  }
}
```

### CloudWatch アラーム
```hcl
resource "aws_cloudwatch_metric_alarm" "route53_health_check" {
  alarm_name          = "${var.environment}-route53-health-check"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "HealthCheckStatus"
  namespace           = "AWS/Route53"
  period              = "60"
  statistic           = "Minimum"
  threshold           = "1"
  alarm_description   = "Route 53 health check failed"

  dimensions = {
    HealthCheckId = aws_route53_health_check.primary.id
  }
}
```

## トラブルシューティング

### よくある問題と解決方法

#### DNS伝播確認
```bash
# ネームサーバー確認
dig NS t-sample.com

# レコード確認
dig A staging.t-sample.com
dig CNAME admin.t-sample.com

# 複数DNSサーバーでの確認
nslookup api.t-sample.com 8.8.8.8
nslookup api.t-sample.com 1.1.1.1
```

#### ALB接続確認
```bash
# ALBエンドポイント直接確認
curl -H "Host: api.t-sample.com" http://alb-dns-name/health

# SSL証明書確認
openssl s_client -connect api.t-sample.com:443 -servername api.t-sample.com
```

## ベストプラクティス

### DNS設計
1. **環境分離**: staging/productionの明確な分離
2. **サブドメイン管理**: 機能別エンドポイント設計
3. **TTL最適化**: 適切な有効期限設定
4. **冗長性**: 複数AZでの可用性確保

### パフォーマンス
1. **エイリアスレコード使用**: CNAMEより高速
2. **適切なTTL**: キャッシュ効率とフェイルオーバーバランス
3. **地理的ルーティング**: 必要に応じた地域最適化

## 関連リソース

### AWS Documentation
- [Route 53 Developer Guide](https://docs.aws.amazon.com/route53/)
- [Route 53 Health Checks](https://docs.aws.amazon.com/route53/latest/DeveloperGuide/health-checks-how-they-work.html)

### Terraform Documentation
- [AWS Provider - Route 53](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_zone)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - マルチドメイン DNS 管理対応 |