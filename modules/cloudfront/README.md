# AWS CloudFront Module

このモジュールは、AWS CloudFrontを使用してコンテンツ配信ネットワーク（CDN）を構築するためのTerraformモジュールです。
t-hpサービスで使用される静的コンテンツ（画像、動画、ドキュメント）と動的コンテンツ（API、HTML）の高速配信を想定して設計されています。

## 機能

- グローバル CDN による高速コンテンツ配信
- S3オリジン（静的コンテンツ）とALBオリジン（動的コンテンツ）のハイブリッド構成
- コンテンツタイプ別の最適化キャッシュ戦略
- WAF統合によるセキュリティ強化
- Origin Access Control（OAC）によるS3セキュリティ
- 地理的制限とアクセス制御
- HTTPS/SSL/TLS暗号化対応

## アーキテクチャ

### CloudFront分散アーキテクチャ
```
┌─────────────────────────────────────────────────────────────┐
│                    Global Edge Locations                   │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────────────────┐ │
│  │   Tokyo     │ │   Seoul     │ │        Others           │ │
│  │             │ │             │ │                         │ │
│  │ • Cache     │ │ • Cache     │ │ • Sydney                │ │
│  │ • Compress  │ │ • Compress  │ │ • Singapore             │ │
│  │ • SSL Term  │ │ • SSL Term  │ │ • Mumbai                │ │
│  └─────────────┘ └─────────────┘ └─────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌──────────────────────────────────────────────────────────────┐
│               CloudFront Distribution                        │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │                Origin Configuration                     │ │
│  │  ┌───────────────────┐    ┌─────────────────────────┐   │ │
│  │  │    S3 Origin      │    │      ALB Origin         │   │ │
│  │  │   (Static)        │    │     (Dynamic)           │   │ │
│  │  │                   │    │                         │   │ │
│  │  │ • Images          │    │ • API Endpoints         │   │ │
│  │  │ • Videos          │    │ • HTML Pages            │   │ │
│  │  │ • Documents       │    │ • Application Logic     │   │ │
│  │  │ • CSS/JS          │    │ • Real-time Data        │   │ │
│  │  └───────────────────┘    └─────────────────────────┘   │ │
│  └─────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────┐
│                      AWS Infrastructure                     │
│  ┌─────────────────────┐    ┌─────────────────────────────┐ │
│  │      S3 Bucket      │    │          ALB + ECS          │ │
│  │                     │    │                             │ │
│  │ • Origin Access     │    │ • Application Load          │ │
│  │   Control (OAC)     │    │   Balancer                  │ │
│  │ • Bucket Policy     │    │ • ECS Services              │ │
│  │ • Versioning        │    │ • Target Groups             │ │
│  └─────────────────────┘    └─────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

### キャッシュ戦略アーキテクチャ
```
┌─────────────────────────────────────────────────────────────┐
│                    Cache Behaviors                          │
│  ┌────────────────────────────────────────────────────────┐ │
│  │              Content Type Optimization                 │ │
│  │                                                        │ │
│  │  ┌─────────────┐ ┌─────────────┐ ┌─────────────────┐   │ │
│  │  │   Images    │ │   Videos    │ │   Documents     │   │ │
│  │  │             │ │             │ │                 │   │ │
│  │  │ • Originals │ │ • Long TTL  │ │ • PDFs          │   │ │
│  │  │   30 days   │ │   30 days   │ │   1 day         │   │ │
│  │  │ • Thumbnails│ │ • Range     │ │ • No Compress   │   │ │
│  │  │   1 hour    │ │   Support   │ │                 │   │ │
│  │  └─────────────┘ └─────────────┘ └─────────────────┘   │ │
│  │                                                        │ │
│  │  ┌─────────────┐ ┌─────────────┐ ┌─────────────────┐   │ │
│  │  │   API       │ │    HTML     │ │    Default      │   │ │
│  │  │             │ │             │ │                 │   │ │
│  │  │ • No Cache  │ │ • 5 minutes │ │ • 1 hour        │   │ │
│  │  │ • All       │ │ • Compress  │ │ • Compress      │   │ │
│  │  │   Headers   │ │ • Limited   │ │ • Basic         │   │ │
│  │  │ • All       │ │   Headers   │ │   Headers       │   │ │
│  │  │   Cookies   │ │             │ │                 │   │ │
│  │  └─────────────┘ └─────────────┘ └─────────────────┘   │ │
│  └────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

### セキュリティアーキテクチャ
```
┌───────────────────────────────────────────────────────────────┐
│                     Security Layers                           │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                  WAF Integration                         │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │              CloudFront WAF                         │ │ │
│  │  │ • DDoS Protection                                   │ │ │
│  │  │ • Rate Limiting                                     │ │ │
│  │  │ • Geo Blocking                                      │ │ │
│  │  │ • Bot Detection                                     │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                │                              │
│                                ▼                              │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │              SSL/TLS Termination                         │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │           Certificate Management                    │ │ │
│  │  │ • TLS 1.2+ Only                                     │ │ │
│  │  │ • SNI Support                                       │ │ │
│  │  │ • Perfect Forward Secrecy                           │ │ │
│  │  │ • Custom Domain Support                             │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                │                              │
│                                ▼                              │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │            Origin Access Control                         │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │              S3 OAC Security                        │ │ │
│  │  │ • Signed Requests (SigV4)                           │ │ │
│  │  │ • Direct S3 Access Blocked                          │ │ │
│  │  │ • CloudFront-only Access                            │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
└───────────────────────────────────────────────────────────────┘
```

## 使用方法

### 基本的な使用例

#### Staging環境（フル機能）
```hcl
module "cloudfront" {
  source = "../../modules/cloudfront"

  environment = "staging"
  
  # S3設定
  t_hp_s3_bucket_domain_name = module.s3.t_hp_bucket_domain_name
  t_hp_s3_bucket_id          = module.s3.t_hp_bucket_id
  
  # ALB設定
  t_hp_front_alb_dns_name = module.alb.t_hp_front_alb_dns_name
  
  # ドメイン設定
  t_hp_domain_name = var.t_hp_domain_name
  
  # セキュリティ設定
  cloudfront_web_acl_arn = module.waf.cloudfront_web_acl_arn
  
  # 共通設定
  enable_https = true
  deploy_flg   = true
}
```

#### Production環境（無効化）
```hcl
# Production環境では現在CloudFrontは使用しない
# 将来的にproduction対応時は以下のように設定

# module "cloudfront" {
#   source = "../../modules/cloudfront"
#
#   environment = "production"
#   
#   # S3設定
#   t_hp_s3_bucket_domain_name = module.s3.t_hp_bucket_domain_name
#   t_hp_s3_bucket_id          = module.s3.t_hp_bucket_id
#   
#   # ALB設定
#   t_hp_front_alb_dns_name = module.alb.t_hp_front_alb_dns_name
#   
#   # ドメイン設定
#   t_hp_domain_name = var.t_hp_domain_name
#   
#   # セキュリティ設定
#   cloudfront_web_acl_arn = module.waf.cloudfront_web_acl_arn
#   
#   # 証明書設定
#   t_hp_cdn_acm_certificate_arn = module.acm.t_hp_cdn_acm_certificate_arn
#   
#   # 共通設定
#   enable_https = true
#   deploy_flg   = true
# }
```

### S3バケットポリシーの設定例

CloudFrontのOACを使用するためのS3バケットポリシー：

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowCloudFrontServicePrincipal",
      "Effect": "Allow",
      "Principal": {
        "Service": "cloudfront.amazonaws.com"
      },
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::your-bucket-name/*",
      "Condition": {
        "StringEquals": {
          "AWS:SourceArn": "arn:aws:cloudfront::account-id:distribution/distribution-id"
        }
      }
    }
  ]
}
```

### Route 53での独自ドメイン設定例

```hcl
# CNAMEレコードでCloudFrontを指定
resource "aws_route53_record" "cdn" {
  zone_id = var.hosted_zone_id
  name    = "cdn.${var.domain_name}"
  type    = "CNAME"
  ttl     = 300
  records = [module.cloudfront.t_hp_cloudfront_domain_name]
}

# ALIASレコードでCloudFrontを指定（推奨）
resource "aws_route53_record" "cdn_alias" {
  zone_id = var.hosted_zone_id
  name    = "cdn.${var.domain_name}"
  type    = "A"

  alias {
    name                   = module.cloudfront.t_hp_cloudfront_domain_name
    zone_id                = module.cloudfront.t_hp_cloudfront_hosted_zone_id
    evaluate_target_health = false
  }
}
```

## 入力変数

| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `environment` | string | - | 環境名（staging, production） |
| `enable_https` | bool | `false` | HTTPS有効化フラグ |
| `t_hp_s3_bucket_domain_name` | string | - | t-hp S3バケットドメイン名 |
| `t_hp_s3_bucket_id` | string | - | t-hp S3バケットID |
| `t_hp_front_alb_dns_name` | string | `""` | t-hp フロントALB DNS名 |
| `t_hp_domain_name` | string | - | t-hpドメイン名 |
| `cloudfront_web_acl_arn` | string | - | CloudFront WebACL ARN |
| `deploy_flg` | bool | `false` | デプロイフラグ |

## 出力値

| 出力名 | 説明 |
|--------|------|
| `t_hp_cloudfront_distribution_id` | t-hp CloudFrontディストリビューションID |
| `t_hp_cloudfront_distribution_arn` | t-hp CloudFrontディストリビューションARN |
| `t_hp_cloudfront_domain_name` | t-hp CloudFrontドメイン名 |
| `t_hp_cloudfront_hosted_zone_id` | t-hp CloudFrontホストゾーンID |

## セキュリティ機能

### Origin Access Control (OAC)
- **S3セキュリティ強化**: S3への直接アクセスを防止
- **署名付きリクエスト**: SigV4による認証
- **CloudFront専用アクセス**: OACによる制御

### SSL/TLS設定
```hcl
# 本番運用時の証明書設定
viewer_certificate {
  cloudfront_default_certificate = false
  acm_certificate_arn            = var.t_hp_cdn_acm_certificate_arn
  ssl_support_method             = "sni-only"
  minimum_protocol_version       = "TLSv1.2_2021"
}
```

### WAF統合
- **DDoS保護**: AWS Shield Standardとの統合
- **レート制限**: 異常トラフィックの制御
- **地理的制限**: 国単位でのアクセス制御
- **ボット検出**: 悪意のあるボットトラフィックの防止

### セキュリティヘッダー設定例

```javascript
// Lambda@Edge関数でセキュリティヘッダーを追加
exports.handler = (event, context, callback) => {
    const response = event.Records[0].cf.response;
    const headers = response.headers;

    headers['strict-transport-security'] = [{
        key: 'Strict-Transport-Security',
        value: 'max-age=31536000; includeSubDomains; preload'
    }];
    
    headers['x-content-type-options'] = [{
        key: 'X-Content-Type-Options',
        value: 'nosniff'
    }];
    
    headers['x-frame-options'] = [{
        key: 'X-Frame-Options',
        value: 'DENY'
    }];
    
    headers['x-xss-protection'] = [{
        key: 'X-XSS-Protection',
        value: '1; mode=block'
    }];

    callback(null, response);
};
```

## パフォーマンス最適化

### キャッシュ戦略の詳細

#### 1. 静的コンテンツの最適化
```hcl
# 原寸画像（長期キャッシュ）
ordered_cache_behavior {
  path_pattern    = "/images/originals/*"
  default_ttl     = 2592000  # 30日
  max_ttl         = 31536000 # 1年
  compress        = true
}

# サムネイル画像（短期キャッシュ）
ordered_cache_behavior {
  path_pattern    = "/images/thumbnails/*"
  default_ttl     = 3600     # 1時間
  max_ttl         = 86400    # 1日
  compress        = true
}
```

#### 2. 動画配信の最適化
```hcl
# 動画ファイル（Range リクエスト対応）
ordered_cache_behavior {
  path_pattern = "/videos/*"
  headers      = ["Range"]
  compress     = false  # 動画は圧縮しない
  default_ttl  = 2592000 # 30日
}
```

#### 3. 動的コンテンツの最適化
```hcl
# API（キャッシュなし）
ordered_cache_behavior {
  path_pattern = "/api/*"
  default_ttl  = 0  # キャッシュしない
  max_ttl      = 0  # キャッシュしない
  headers      = ["*"]  # 全ヘッダー転送
  cookies      = "all"  # 全Cookie転送
}
```

### 圧縮最適化
- **Gzip圧縮**: テキスト系ファイルの自動圧縮
- **Brotli圧縮**: より効率的な圧縮（対応ブラウザ）
- **画像最適化**: WebP形式への自動変換（Lambda@Edge）

### パフォーマンス監視

```bash
# CloudFrontのキャッシュヒット率確認
aws cloudwatch get-metric-statistics \
  --namespace AWS/CloudFront \
  --metric-name CacheHitRate \
  --dimensions Name=DistributionId,Value=E1234567890 \
  --start-time 2024-09-16T00:00:00Z \
  --end-time 2024-09-17T00:00:00Z \
  --period 3600 \
  --statistics Average
```

## 監視・アラート

### CloudWatchメトリクス

#### 重要メトリクス
- **Requests**: リクエスト数
- **BytesDownloaded**: ダウンロードバイト数
- **CacheHitRate**: キャッシュヒット率
- **OriginLatency**: オリジンレイテンシ
- **4xxErrorRate**: 4xxエラー率
- **5xxErrorRate**: 5xxエラー率

#### アラーム設定例
```hcl
# キャッシュヒット率低下アラーム
resource "aws_cloudwatch_metric_alarm" "cache_hit_rate" {
  alarm_name          = "${var.environment}-cloudfront-cache-hit-rate"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CacheHitRate"
  namespace           = "AWS/CloudFront"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"  # 80%未満でアラート
  alarm_description   = "CloudFront cache hit rate below 80%"

  dimensions = {
    DistributionId = aws_cloudfront_distribution.t_hp_static_distribution[0].id
  }
}

# 5xxエラー率アラーム
resource "aws_cloudwatch_metric_alarm" "error_rate_5xx" {
  alarm_name          = "${var.environment}-cloudfront-5xx-error-rate"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "5xxErrorRate"
  namespace           = "AWS/CloudFront"
  period              = "300"
  statistic           = "Average"
  threshold           = "5"   # 5%以上でアラート
  alarm_description   = "CloudFront 5xx error rate above 5%"

  dimensions = {
    DistributionId = aws_cloudfront_distribution.t_hp_static_distribution[0].id
  }
}
```

### ログ分析

#### CloudFront アクセスログ
```hcl
# S3バケットでのログ保存設定
logging_config {
  include_cookies = false
  bucket          = aws_s3_bucket.cloudfront_logs.bucket_domain_name
  prefix          = "cloudfront-logs/"
}
```

#### Real-time Logs
```hcl
# リアルタイムログの設定
resource "aws_cloudfront_realtime_log_config" "main" {
  name          = "${var.environment}-cloudfront-realtime-logs"
  endpoint_config {
    stream_type = "Kinesis"
    kinesis_stream_config {
      role_arn   = aws_iam_role.cloudfront_logs.arn
      stream_arn = aws_kinesis_stream.cloudfront_logs.arn
    }
  }
  fields = [
    "timestamp",
    "c-ip",
    "time-to-first-byte",
    "sc-status",
    "sc-bytes",
    "cs-method",
    "cs-protocol",
    "cs-host",
    "cs-uri-stem"
  ]
}
```

## コスト見積もり

### CloudFront料金体系

#### データ転送料金（東京リージョンベース）
- **最初の10TB/月**: $0.114/GB
- **次の40TB/月**: $0.089/GB
- **次の100TB/月**: $0.086/GB
- **次の350TB/月**: $0.084/GB

#### リクエスト料金
- **HTTP/HTTPSリクエスト**: $0.009/10,000リクエスト
- **追加料金**: Origin Shield使用時のみ

### 環境別コスト見積もり

#### Staging環境（月間100GB、100万リクエスト）
- **データ転送**: $11.40/月
- **リクエスト**: $0.90/月
- **その他**: $2-3/月（WAF、ログ等）
- **合計**: 約$15-16/月

#### Production環境（月間1TB、1000万リクエスト）
- **データ転送**: $114/月
- **リクエスト**: $9/月
- **その他**: $10-15/月（WAF、ログ等）
- **合計**: 約$135-140/月

### コスト最適化戦略

#### 1. Price Class最適化
```hcl
# アジア太平洋地域のみ使用でコスト削減
price_class = "PriceClass_200"  # All edges except South America

# 北米・ヨーロッパのみの場合
# price_class = "PriceClass_100"
```

#### 2. キャッシュ効率化
- **TTL最適化**: 適切なキャッシュ期間設定
- **圧縮活用**: データ転送量削減
- **Origin Shield**: 大量リクエスト時のOrigin負荷軽減

#### 3. 不要なヘッダー転送の削減
```hcl
forwarded_values {
  query_string = false
  headers      = ["CloudFront-Forwarded-Proto"]  # 最小限に
  cookies {
    forward = "none"  # 不要なCookieは転送しない
  }
}
```

## トラブルシューティング

### よくある問題と解決方法

#### 1. キャッシュが効かない
```bash
# キャッシュ動作の確認
curl -I https://your-domain.com/path/to/file
# X-Cache: Hit from cloudfront を確認

# キャッシュの強制削除
aws cloudfront create-invalidation \
  --distribution-id E1234567890 \
  --paths "/*"
```

#### 2. オリジンアクセスエラー
```bash
# Origin Access Control設定確認
aws cloudfront get-origin-access-control \
  --id E1234567890

# S3バケットポリシー確認
aws s3api get-bucket-policy --bucket your-bucket-name
```

#### 3. SSL証明書エラー
```bash
# 証明書の状態確認
aws acm describe-certificate \
  --certificate-arn arn:aws:acm:us-east-1:123456789012:certificate/12345678-1234-1234-1234-123456789012

# CloudFrontでの証明書使用確認
aws cloudfront get-distribution --id E1234567890
```

#### 4. WAF ブロックエラー
```bash
# WAF ログの確認
aws logs filter-log-events \
  --log-group-name aws-waf-logs-cloudfront \
  --start-time 1695772800000 \
  --filter-pattern "{ $.action = \"BLOCK\" }"
```

### デバッグツール

#### CloudFront Response Headers Tool
```javascript
// ブラウザコンソールで実行
fetch('https://your-domain.com/test-file', {method: 'HEAD'})
  .then(response => {
    console.log('CF-Cache-Status:', response.headers.get('X-Cache'));
    console.log('CF-Ray:', response.headers.get('CF-Ray'));
    console.log('Age:', response.headers.get('Age'));
  });
```

#### Performance Analysis
```bash
# WebPageTestでパフォーマンス分析
# https://www.webpagetest.org/

# GTmetrixでの分析
# https://gtmetrix.com/

# Lighthouseでの分析
lighthouse https://your-domain.com --output=json
```

## ベストプラクティス

### セキュリティ
1. **OAC使用**: Origin Access Identityではなく、Origin Access Controlを使用
2. **WAF統合**: CloudFront専用WAFルールの適用
3. **HTTPS強制**: redirect-to-httpsの設定
4. **セキュリティヘッダー**: Lambda@Edgeでの追加

### パフォーマンス
1. **適切なTTL**: コンテンツタイプに応じた最適化
2. **圧縮活用**: Gzip/Brotli圧縮の有効化
3. **Price Class**: 必要な地域のみの選択
4. **HTTP/2**: 自動的に有効

### 運用
1. **監視設定**: キャッシュヒット率とエラー率の監視
2. **ログ分析**: アクセスパターンの定期的な確認
3. **無効化戦略**: 計画的なキャッシュクリア
4. **テスト環境**: 本番前の動作確認

### コスト最適化
1. **キャッシュ戦略**: 長期キャッシュ可能なコンテンツの特定
2. **圧縮**: データ転送量の削減
3. **不要ヘッダー**: 転送ヘッダーの最小化
4. **Price Class**: 必要地域の精査

## 関連リソース

### AWS Documentation
- [Amazon CloudFront Developer Guide](https://docs.aws.amazon.com/cloudfront/)
- [CloudFront Security Best Practices](https://docs.aws.amazon.com/cloudfront/latest/DeveloperGuide/security.html)
- [Origin Access Control](https://docs.aws.amazon.com/cloudfront/latest/DeveloperGuide/private-content-restricting-access-to-s3.html)

### Terraform Documentation
- [AWS Provider - CloudFront Distribution](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_distribution)
- [AWS Provider - CloudFront OAC](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_origin_access_control)

### パフォーマンス最適化
- [CloudFront Caching Best Practices](https://docs.aws.amazon.com/cloudfront/latest/DeveloperGuide/cache-hit-ratio.html)
- [Lambda@Edge Examples](https://docs.aws.amazon.com/lambda/latest/dg/lambda-edge.html)

### 監視・運用ツール
- [CloudFront Monitoring](https://docs.aws.amazon.com/cloudfront/latest/DeveloperGuide/monitoring-using-cloudwatch.html)
- [AWS X-Ray with CloudFront](https://docs.aws.amazon.com/xray/latest/devguide/xray-services-cloudfront.html)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - t-hp ハイブリッドCDN構成対応 |