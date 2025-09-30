# AWS Certificate Manager (ACM) Module

このモジュールは、AWS Certificate Manager (ACM)を使用してSSL/TLS証明書を管理するためのTerraformモジュールです。
t-hpサービス、t-sampleサービス、t-pocketサービスで使用される複数のドメインの証明書を自動的に発行・検証することを想定して設計されています。

## 機能

- SSL/TLS証明書の自動発行
- DNS検証による証明書の自動検証
- ワイルドカード証明書対応
- 複数サービス・複数ドメインの統合管理
- 環境別の証明書管理（staging/production）
- Route 53との連携による自動DNS検証
- 証明書の自動更新対応

## アーキテクチャ

### 証明書管理アーキテクチャ
```
┌───────────────────────────────────────────────────────────────────┐
│                    AWS Certificate Manager                        │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │                   t-sample Service                         │   │
│  │  ┌──────────────────┐  ┌─────────────────────────────────┐ │   │
│  │  │   App Domain     │  │         API Domains             │ │   │
│  │  │                  │  │                                 │ │   │
│  │  │ • t-sample.com   │  │ • api.t-sample.com              │ │   │
│  │  │ • *.t-sample.com │  │ • *.api.t-sample.com            │ │   │
│  │  │                  │  │ • admin.api.t-sample.com        │ │   │
│  │  │                  │  │ • *.admin.api.t-sample.com      │ │   │
│  │  └──────────────────┘  └─────────────────────────────────┘ │   │
│  └────────────────────────────────────────────────────────────┘   │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │               t-pocket Service (Staging)                   │   │
│  │  ┌─────────────────────────────────────────────────────┐   │   │
│  │  │              App Domain                             │   │   │
│  │  │                                                     │   │   │
│  │  │ • t-pocket.jp                                       │   │   │
│  │  │ • *.t-pocket.jp                                     │   │   │
│  │  └─────────────────────────────────────────────────────┘   │   │
│  └────────────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────────────┐  │
│  │                t-hp Service (Staging)                       │  │
│  │  ┌───────────────────────┐  ┌─────────────────────────────┐ │  │
│  │  │       Front App       │  │           Admin App         │ │  │
│  │  │                       │  │                             │ │  │
│  │  │ • flooring.tajima.jp  │  │ • admin.flooring.tajima.jp  │ │  │
│  │  │ • *.flooring.tajima.jp│  │ • *.admin.flooring.tajima.jp│ │  │
│  │  │                       │  │                             │ │  │
│  │  └───────────────────────┘  └─────────────────────────────┘ │  │
│  │  ┌───────────────────────────────────────────────────────┐  │  │
│  │  │                  CDN Domain                           │  │  │
│  │  │                                                       │  │  │
│  │  │ • cdn.flooring.tajima.jp                              │  │  │
│  │  │ • *.cdn.flooring.tajima.jp                            │  │  │
│  │  └───────────────────────────────────────────────────────┘  │  │
│  └─────────────────────────────────────────────────────────────┘  │
└───────────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌──────────────────────────────────────────────────────────────┐
│                      Route 53                                │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │              DNS Validation Records                     │ │
│  │                                                         │ │
│  │ • _acmchallenge.t-sample.com       → CNAME              │ │
│  │ • _acmchallenge.api.t-sample.com   → CNAME              │ │
│  │ • _acmchallenge.admin.api.t-sample.com → CNAME          │ │
│  │ • _acmchallenge.t-pocket.jp        → CNAME              │ │
│  │ • _acmchallenge.flooring.tajima.jp → Manual Setup       │ │
│  │ • _acmchallenge.admin.flooring.tajima.jp → Manual Setup │ │
│  └─────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────┘
```

### 証明書検証フロー
```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   Request   │    │    ACM      │    │   Route53   │
│ Certificate │───▶│  Issues     │───▶│  Creates    │
│             │    │Certificate  │    │DNS Records  │
└─────────────┘    └─────────────┘    └─────────────┘
                           │                  │
                           ▼                  ▼
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   Domain    │◄───│ Validates   │◄───│   Domain    │
│  Ownership  │    │   Domain    │    │ Resolution  │
│             │    │             │    │             │
└─────────────┘    └─────────────┘    └─────────────┘
                           │
                           ▼
┌─────────────┐    ┌─────────────┐
│ Certificate │    │  Ready for  │
│   Active    │◄───│   Usage     │
│             │    │             │
└─────────────┘    └─────────────┘
```

## 使用方法

### 基本的な使用例

#### Production環境
```hcl
module "acm" {
  source = "../../modules/acm"

  environment = "production"
  
  # t-sample関連設定
  app_name             = "t-sample"
  domain_name          = var.t_sample_domain_name
  t_sample_domain_name = var.t_sample_domain_name
  t_sample_zone_zone_id = module.route53.t_sample_zone_id
  
  # t-pocket関連設定（productionでは無効）
  t_pocket_domain_name = var.t_pocket_domain_name
  t_pocket_zone_id     = module.route53.t_pocket_zone_id
  
  # t-hp関連設定（productionでは無効）
  t_hp_domain_name     = var.t_hp_domain_name
  
  # 共通設定
  is_overwrite = true
  enable_https = true
  deploy_flg   = true
}
```

#### Staging環境
```hcl
module "acm" {
  source = "../../modules/acm"

  environment = "staging"
  
  # t-sample関連設定
  app_name             = "t-sample"
  domain_name          = var.t_sample_domain_name
  t_sample_domain_name = var.t_sample_domain_name
  t_sample_zone_zone_id = module.route53.t_sample_zone_id
  
  # t-pocket関連設定（stagingで有効）
  t_pocket_domain_name = var.t_pocket_domain_name
  t_pocket_zone_id     = module.route53.t_pocket_zone_id
  
  # t-hp関連設定（stagingで有効）
  t_hp_domain_name     = var.t_hp_domain_name
  
  # 共通設定
  is_overwrite = true
  enable_https = true
  deploy_flg   = true
}
```

### ALBでの証明書使用例

```hcl
# Application Load Balancer Listener
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.main.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS-1-2-2017-01"
  certificate_arn   = module.acm.t_sample_app_cert_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}

# 追加証明書の関連付け（複数ドメイン対応）
resource "aws_lb_listener_certificate" "api" {
  listener_arn    = aws_lb_listener.https.arn
  certificate_arn = module.acm.t_sample_api_cert_arn
}

resource "aws_lb_listener_certificate" "admin_api" {
  listener_arn    = aws_lb_listener.https.arn
  certificate_arn = module.acm.t_sample_api_admin_cert_arn
}
```

### CloudFrontでの証明書使用例

```hcl
resource "aws_cloudfront_distribution" "main" {
  # CloudFrontの設定...

  viewer_certificate {
    acm_certificate_arn      = module.acm.t_hp_front_acm_certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
}
```

## 入力変数

| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `environment` | string | - | 環境名（staging, production） |
| `app_name` | string | - | アプリケーション名 |
| `domain_name` | string | - | メインドメイン名 |
| `t_sample_domain_name` | string | - | t-sampleサービスのドメイン名 |
| `t_sample_zone_zone_id` | string | - | t-sampleのRoute 53ゾーンID |
| `t_pocket_domain_name` | string | - | t-pocketサービスのドメイン名 |
| `t_pocket_zone_id` | string | - | t-pocketのRoute 53ゾーンID |
| `t_hp_domain_name` | string | - | t-hpサービスのドメイン名 |
| `is_overwrite` | bool | - | Route 53レコードの上書き許可 |
| `enable_https` | bool | `false` | HTTPS有効化フラグ |
| `deploy_flg` | bool | `false` | デプロイフラグ |

## 出力値

| 出力名 | 説明 |
|--------|------|
| `app_name` | アプリケーション名 |
| `domain_name` | メインドメイン名 |
| `t_sample_domain_name` | t-sampleドメイン名 |
| `t_hp_front_acm_certificate_arn` | t-hp フロント証明書ARN |
| `t_hp_admin_acm_certificate_arn` | t-hp 管理画面証明書ARN |

## セキュリティ機能

### TLS設定
- **最新TLSバージョン**: TLS 1.2以上をサポート
- **セキュアな暗号化スイート**: AWS推奨の暗号化設定
- **Perfect Forward Secrecy**: サポート済み

### 証明書管理
- **自動検証**: DNS検証による自動化
- **自動更新**: AWS管理による自動更新
- **ワイルドカード対応**: サブドメインの包括的カバー

### DNS セキュリティ
```hcl
# Route 53での安全なDNS検証設定
resource "aws_route53_record" "cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.example.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  zone_id = var.zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.record]
  
  # セキュリティ: 既存レコードの上書きを制御
  allow_overwrite = var.is_overwrite
}
```

## パフォーマンス最適化

### 証明書の効率的な管理
1. **バッチ検証**: 複数ドメインの一括検証
2. **並列処理**: for_eachを使用した並列リソース作成
3. **キャッシュ最適化**: DNS TTL設定の最適化

### リソース最適化
```hcl
# ライフサイクル管理
lifecycle {
  create_before_destroy = true
}

# 条件付きリソース作成
resource "aws_acm_certificate" "conditional" {
  count = var.environment == "staging" ? 1 : 0
  # 設定...
}
```

## 監視・アラート

### CloudWatchアラーム設定例

```hcl
# 証明書有効期限監視
resource "aws_cloudwatch_metric_alarm" "certificate_expiry" {
  alarm_name          = "${var.environment}-certificate-expiry"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "DaysToExpiry"
  namespace           = "AWS/CertificateManager"
  period              = "86400"  # 1日
  statistic           = "Average"
  threshold           = "30"     # 30日前にアラート
  alarm_description   = "Certificate expiring within 30 days"
  
  dimensions = {
    CertificateArn = aws_acm_certificate.example.arn
  }
}
```

### SSL/TLS監視スクリプト例

```bash
#!/bin/bash
# SSL証明書の有効性チェック

check_ssl_certificate() {
  local domain=$1
  local expiry_date=$(echo | openssl s_client -servername $domain -connect $domain:443 2>/dev/null | openssl x509 -noout -dates | grep notAfter | cut -d= -f2)
  
  if [ -n "$expiry_date" ]; then
    echo "Certificate for $domain expires on: $expiry_date"
  else
    echo "Failed to retrieve certificate for $domain"
  fi
}

# 各ドメインの証明書チェック
check_ssl_certificate "api.t-sample.com"
check_ssl_certificate "admin.api.t-sample.com"
check_ssl_certificate "t-sample.com"
check_ssl_certificate "t-pocket.jp"
check_ssl_certificate "flooring.tajima.jp"
check_ssl_certificate "admin.flooring.tajima.jp"
```

## コスト見積もり

### ACM料金体系
- **証明書発行**: 無料（パブリック証明書）
- **DNS検証**: 無料
- **証明書更新**: 無料（自動）

### Route 53 DNS検証コスト
- **DNSクエリ**: $0.40/100万クエリ
- **ホストゾーン**: $0.50/月/ゾーン

### 環境別コスト見積もり

#### Production環境
- **証明書**: 無料
- **Route 53 DNS**: 約$5-10/月
- **CloudWatch監視**: 約$1-2/月
- **合計**: 約$6-12/月

#### Staging環境
- **証明書**: 無料
- **Route 53 DNS**: 約$3-5/月
- **CloudWatch監視**: 約$1-2/月
- **合計**: 約$4-7/月

## トラブルシューティング

### よくある問題と解決方法

#### 1. DNS検証の失敗
```bash
# DNSレコード確認
dig _acmchallenge.t-sample.com CNAME
dig _acmchallenge.t-pocket.jp CNAME

# Route 53での検証レコード確認
aws route53 list-resource-record-sets --hosted-zone-id ZXXXXXXXXXXXXX
```

#### 2. 証明書の状態確認
```bash
# 証明書一覧取得
aws acm list-certificates --region ap-northeast-1

# 証明書詳細確認
aws acm describe-certificate --certificate-arn arn:aws:acm:region:account:certificate/certificate-id
```

#### 3. t-hp手動DNS検証手順
```bash
# 1. 証明書のDNS検証レコードを取得
aws acm describe-certificate --certificate-arn $CERT_ARN | jq '.Certificate.DomainValidationOptions'

# 2. クライアントに以下を依頼（t-hp用手動設定）
# - CNAME レコード名: _acmchallenge.flooring.tajima.jp
# - CNAME レコード値: _xxxxxxxx.acmvalidations.aws.
# - TTL: 300秒以上
```

#### 4. CloudFront証明書エラー
```bash
# CloudFront用証明書はus-east-1リージョンが必要
aws acm list-certificates --region us-east-1

# 証明書の再発行
terraform apply -replace="aws_acm_certificate.cloudfront_cert"
```

### デバッグコマンド集

```bash
# SSL証明書の詳細確認
openssl s_client -servername t-sample.com -connect t-sample.com:443 -showcerts
openssl s_client -servername flooring.tajima.jp -connect flooring.tajima.jp:443 -showcerts

# 証明書チェーンの確認
openssl s_client -connect t-sample.com:443 -showcerts </dev/null | openssl x509 -noout -text

# DNS伝播確認
nslookup _acmchallenge.t-sample.com 8.8.8.8
nslookup _acmchallenge.flooring.tajima.jp 8.8.8.8
```

## ベストプラクティス

### 証明書管理
1. **ワイルドカード使用**: サブドメインの柔軟な管理
2. **環境分離**: staging/productionでの証明書分離
3. **自動検証**: DNS検証の自動化推進
4. **監視設定**: 有効期限の事前監視

### セキュリティ
1. **TLS設定**: 最新のTLSバージョン使用
2. **暗号化スイート**: 強固な暗号化設定
3. **HSTS**: HTTP Strict Transport Securityの有効化
4. **証明書透明性**: Certificate Transparencyログの監視

### 運用
1. **自動化**: Terraformによる完全自動化
2. **バックアップ**: 証明書設定の版管理
3. **ドキュメント**: DNS検証手順の文書化
4. **テスト**: SSL Labs等でのセキュリティテスト

### DNS検証の最適化
```hcl
# TTL設定の最適化
resource "aws_route53_record" "cert_validation" {
  ttl = 60  # 検証用は短時間に設定
  
  # 本番運用後は長めに設定
  # ttl = 300
}
```

## 関連リソース

### AWS Documentation
- [AWS Certificate Manager User Guide](https://docs.aws.amazon.com/acm/)
- [SSL/TLS Certificates for CloudFront](https://docs.aws.amazon.com/cloudfront/latest/DeveloperGuide/cnames-and-https-requirements.html)
- [Route 53 DNS Validation](https://docs.aws.amazon.com/acm/latest/userguide/dns-validation.html)

### Terraform Documentation
- [AWS Provider - ACM](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate)
- [AWS Provider - Route 53](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record)

### セキュリティ参考資料
- [SSL Labs SSL Test](https://www.ssllabs.com/ssltest/)
- [Mozilla SSL Configuration Generator](https://ssl-config.mozilla.org/)
- [OWASP Transport Layer Protection](https://owasp.org/www-project-cheat-sheets/cheatsheets/Transport_Layer_Protection_Cheat_Sheet.html)

### 運用ツール
- [Let's Encrypt Certificate Checker](https://letsdebug.net/)
- [SSL Checker](https://www.sslshopper.com/ssl-checker.html)
- [DNS Propagation Checker](https://dnschecker.org/)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - マルチサービス SSL/TLS 証明書管理対応 |