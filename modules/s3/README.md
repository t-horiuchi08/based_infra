# S3 Module

このモジュールは、AWS S3バケットを作成・管理するためのTerraformモジュールです。
アプリケーションのファイルストレージ、静的コンテンツホスティング、バッチ処理用ファイル管理などの用途に対応します。

## 機能

- S3バケットの作成と管理
- バージョニング設定
- サーバーサイド暗号化（SSE-S3）
- CORS設定によるクロスオリジンアクセス制御
- バケットポリシーによるアクセス制御
- 静的ウェブサイトホスティング（T-HP用）
- ライフサイクルポリシー管理
- アクセスログの設定

## アーキテクチャ

### バケット構成
```
┌──────────────────────────────────────────────────────────────┐
│                        S3 Buckets                            │
│                                                              │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │            Batch Processing Bucket                      │ │
│  │                                                         │ │
│  │  Purpose: ファイルアップロード、バッチ処理用                  │ │
│  │  Access: ECSタスクからのプライベートアクセス                 │　│
│  │  Encryption: SSE-S3 (AES256)                            │ │
│  │  Versioning: Disabled                                   │ │
│  │                                                         │ │
│  │  Structure:                                             │ │
│  │  ├── uploads/          # アップロードファイル              │ │
│  │  ├── processed/        # 処理済みファイル                 │ │
│  │  ├── temp/             # 一時ファイル                    │ │
│  │  └── archives/         # アーカイブファイル               │ │
│  └────────────────────────────────────────────────────────┘ │
│                                                             │
│  ┌────────────────────────────────────────────────────────┐ │
│  │         T-HP Static Bucket (Staging Only)              │ │
│  │                                                        │ │
│  │  Purpose: 静的ファイルホスティング                         │ │
│  │  Access: パブリック読み取り（CORS制御）                    │ │
│  │  Encryption: SSE-S3 (AES256)                           │ │
│  │  CORS: 特定オリジンからのアクセス許可                       │ │
│  │                                                        │ │
│  │  Structure:                                            │ │
│  │  ├── assets/           # CSS、JS、画像ファイル            │ │
│  │  ├── uploads/          # ユーザーアップロード              │ │
│  │  └── documents/        # PDFなどのドキュメント            │ │
│  └────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

### アクセスパターン
```
┌──────────────────────────────────────────────────────────────┐
│                     Access Patterns                          │
│                                                              │
│  Batch Processing Bucket:                                    │
│  ┌─────────────────────────────────────────────────────┐     │
│  │   ECS Tasks  ◄──────► VPC Endpoint ◄──────► S3      │     │
│  │              Private Access via VPC Endpoint        │     │
│  └─────────────────────────────────────────────────────┘     │
│                                                              │
│  T-HP Static Bucket:                                         │
│  ┌─────────────────────────────────────────────────────┐     │
│  │   CloudFront ◄──────► S3 Origin                     │     │
│  │   Web Browser ◄──────► CloudFront                   │     │
│  │              Public Access via CloudFront           │     │
│  └─────────────────────────────────────────────────────┘     │
└──────────────────────────────────────────────────────────────┘
```

## 使用方法

### 基本的な使用例

#### バッチ処理用バケット
```hcl
module "s3" {
  source = "../../modules/s3"

  environment = "production"
  
  # バッチ処理用バケット
  create_batch_bucket = true
  batch_bucket_name   = "company-batch-production"
  
  # バージョニング設定
  versioning_enabled = false  # コスト最適化のため無効
  
  # ライフサイクル設定
  lifecycle_rules = [
    {
      id      = "delete-temp-files"
      prefix  = "temp/"
      enabled = true
      expiration_days = 7
    },
    {
      id      = "archive-old-files"
      prefix  = "processed/"
      enabled = true
      transition_days = 30
      transition_storage_class = "GLACIER"
    }
  ]
  
  # アクセスログ
  logging_enabled = true
  logging_bucket  = "company-logs-bucket"
  logging_prefix  = "s3-access-logs/"
}
```

#### 静的ファイルホスティング（Staging）
```hcl
module "s3" {
  source = "../../modules/s3"

  environment = "staging"
  
  # 静的ファイル用バケット
  create_static_bucket = true
  static_bucket_name   = "t-hp-static-staging"
  
  # 静的ウェブサイトホスティング
  website_enabled = true
  website_index_document = "index.html"
  website_error_document = "error.html"
  
  # CORS設定
  cors_rules = [
    {
      allowed_origins = ["https://staging.t-hp.example.com"]
      allowed_methods = ["GET", "HEAD", "POST"]
      allowed_headers = ["*"]
      expose_headers  = ["ETag"]
      max_age_seconds = 3000
    }
  ]
  
  # パブリックアクセス設定
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}
```

## 入力変数

### 基本設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `environment` | string | - | 環境名（staging, production） |
| `create_batch_bucket` | bool | `true` | バッチ処理用バケット作成フラグ |
| `batch_bucket_name` | string | - | バッチ処理用バケット名 |
| `create_static_bucket` | bool | `false` | 静的ファイル用バケット作成フラグ |
| `static_bucket_name` | string | - | 静的ファイル用バケット名 |

### セキュリティ設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `versioning_enabled` | bool | `false` | バージョニング有効化 |
| `encryption_algorithm` | string | `AES256` | 暗号化アルゴリズム |
| `kms_key_id` | string | `""` | KMS暗号化キーID（空の場合SSE-S3） |
| `force_destroy` | bool | `false` | 強制削除フラグ |

### パブリックアクセス制御
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `block_public_acls` | bool | `true` | パブリックACLブロック |
| `block_public_policy` | bool | `true` | パブリックポリシーブロック |
| `ignore_public_acls` | bool | `true` | パブリックACL無視 |
| `restrict_public_buckets` | bool | `true` | パブリックバケット制限 |

### CORS設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `cors_enabled` | bool | `false` | CORS有効化 |
| `cors_allowed_origins` | list(string) | `[]` | 許可オリジンリスト |
| `cors_allowed_methods` | list(string) | `["GET","HEAD"]` | 許可メソッドリスト |
| `cors_allowed_headers` | list(string) | `["*"]` | 許可ヘッダーリスト |
| `cors_expose_headers` | list(string) | `[]` | 公開ヘッダーリスト |
| `cors_max_age_seconds` | number | `3000` | プリフライトキャッシュ時間 |

### ライフサイクル設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `lifecycle_enabled` | bool | `false` | ライフサイクルルール有効化 |
| `expiration_days` | number | `90` | オブジェクト削除日数 |
| `transition_days` | number | `30` | ストレージクラス移行日数 |
| `transition_storage_class` | string | `GLACIER` | 移行先ストレージクラス |

## 出力値

| 出力名 | 説明 |
|--------|------|
| `batch_bucket_id` | バッチ処理用バケットID |
| `batch_bucket_arn` | バッチ処理用バケットARN |
| `batch_bucket_domain_name` | バッチ処理用バケットドメイン名 |
| `batch_bucket_regional_domain_name` | バッチ処理用バケットリージョナルドメイン名 |
| `static_bucket_id` | 静的ファイル用バケットID |
| `static_bucket_arn` | 静的ファイル用バケットARN |
| `static_bucket_website_endpoint` | 静的ウェブサイトエンドポイント |
| `static_bucket_website_domain` | 静的ウェブサイトドメイン |

## セキュリティ機能

### 暗号化
```hcl
# デフォルト暗号化設定
resource "aws_s3_bucket_server_side_encryption_configuration" "main" {
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"  # またはKMS
    }
  }
}
```

### バケットポリシー
```hcl
# VPCエンドポイントからのアクセス制限
data "aws_iam_policy_document" "bucket_policy" {
  statement {
    sid    = "AllowVPCEndpointAccess"
    effect = "Allow"
    
    principals {
      type        = "*"
      identifiers = ["*"]
    }
    
    actions = ["s3:*"]
    
    resources = [
      aws_s3_bucket.main.arn,
      "${aws_s3_bucket.main.arn}/*"
    ]
    
    condition {
      test     = "StringEquals"
      variable = "aws:SourceVpce"
      values   = [var.vpc_endpoint_id]
    }
  }
}
```

### アクセスログ
```hcl
# アクセスログ設定
resource "aws_s3_bucket_logging" "main" {
  bucket = aws_s3_bucket.main.id
  
  target_bucket = var.logging_bucket
  target_prefix = "s3-access-logs/${var.bucket_name}/"
}
```

## パフォーマンス最適化

### マルチパートアップロード
```bash
# 大容量ファイルのアップロード
aws s3 cp large-file.zip s3://bucket-name/ \
  --storage-class STANDARD_IA \
  --metadata key=value
```

### Transfer Acceleration
```hcl
# 高速転送の有効化
resource "aws_s3_bucket_accelerate_configuration" "main" {
  bucket = aws_s3_bucket.main.id
  status = "Enabled"
}
```

### リクエストメトリクス
```hcl
# CloudWatchメトリクス設定
resource "aws_s3_bucket_metric" "main" {
  bucket = aws_s3_bucket.main.id
  name   = "entire-bucket"
}
```

## コスト最適化

### ストレージクラスの選択
| クラス | 用途 | 料金（東京/GB） | 取得料金 |
|--------|------|----------------|----------|
| STANDARD | 頻繁にアクセス | $0.025 | なし |
| STANDARD_IA | 月1回程度アクセス | $0.019 | $0.01/GB |
| GLACIER_IR | 四半期に1回アクセス | $0.015 | $0.03/GB |
| GLACIER | 年1回アクセス | $0.005 | $0.01/GB + 時間 |
| DEEP_ARCHIVE | ほぼアクセスなし | $0.002 | $0.02/GB + 12時間 |

### ライフサイクルポリシー例
```hcl
# 段階的なストレージクラス移行
lifecycle_rule {
  id      = "optimize-storage"
  enabled = true
  
  transition {
    days          = 30
    storage_class = "STANDARD_IA"
  }
  
  transition {
    days          = 90
    storage_class = "GLACIER"
  }
  
  expiration {
    days = 365
  }
}
```

## 監視・アラート

### CloudWatchメトリクス
```bash
# バケットサイズの確認
aws cloudwatch get-metric-statistics \
  --namespace AWS/S3 \
  --metric-name BucketSizeBytes \
  --dimensions Name=BucketName,Value=bucket-name \
              Name=StorageType,Value=StandardStorage \
  --start-time 2024-09-01T00:00:00Z \
  --end-time 2024-09-17T00:00:00Z \
  --period 86400 \
  --statistics Average

# リクエスト数の確認
aws cloudwatch get-metric-statistics \
  --namespace AWS/S3 \
  --metric-name AllRequests \
  --dimensions Name=BucketName,Value=bucket-name \
  --period 3600 \
  --statistics Sum
```

### イベント通知
```hcl
# オブジェクト作成時の通知
resource "aws_s3_bucket_notification" "main" {
  bucket = aws_s3_bucket.main.id
  
  lambda_function {
    lambda_function_arn = aws_lambda_function.processor.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "uploads/"
    filter_suffix       = ".csv"
  }
}
```

## 料金見積もり

### Production環境（バッチ処理バケット）
| 項目 | 容量/回数 | 単価 | 月額料金 |
|------|-----------|------|----------|
| ストレージ（STANDARD） | 100GB | $0.025/GB | 約280円 |
| リクエスト（PUT） | 10,000回 | $0.005/1000回 | 約6円 |
| リクエスト（GET） | 100,000回 | $0.0004/1000回 | 約5円 |
| データ転送（VPCエンドポイント） | 50GB | $0.01/GB | 約56円 |
| **合計** | | | **約347円** |

### Staging環境（静的ファイルバケット）
| 項目 | 容量/回数 | 単価 | 月額料金 |
|------|-----------|------|----------|
| ストレージ（STANDARD） | 10GB | $0.025/GB | 約28円 |
| リクエスト（GET） | 1,000,000回 | $0.0004/1000回 | 約45円 |
| データ転送（インターネット） | 100GB | $0.114/GB | 約1,280円 |
| **合計** | | | **約1,353円** |

## トラブルシューティング

### アクセス拒否エラー
1. バケットポリシーの確認
2. IAMロール/ポリシーの確認
3. VPCエンドポイントポリシーの確認
4. パブリックアクセス設定の確認

### CORS エラー
```javascript
// ブラウザコンソールでCORSヘッダー確認
fetch('https://bucket.s3.amazonaws.com/file')
  .then(response => {
    console.log(response.headers.get('access-control-allow-origin'));
  });
```

### パフォーマンス問題
1. Transfer Accelerationの有効化検討
2. マルチパートアップロードの閾値調整
3. 同時接続数の最適化
4. CloudFrontによるキャッシュ活用

## バックアップ・災害復旧

### クロスリージョンレプリケーション
```hcl
# 別リージョンへの自動レプリケーション
resource "aws_s3_bucket_replication_configuration" "main" {
  role   = aws_iam_role.replication.arn
  bucket = aws_s3_bucket.main.id
  
  rule {
    id     = "replicate-all"
    status = "Enabled"
    
    destination {
      bucket        = aws_s3_bucket.replica.arn
      storage_class = "STANDARD_IA"
    }
  }
}
```

### バージョニングとMFA削除
```hcl
# 誤削除防止
resource "aws_s3_bucket_versioning" "main" {
  bucket = aws_s3_bucket.main.id
  
  versioning_configuration {
    status     = "Enabled"
    mfa_delete = "Enabled"
  }
}
```

## ベストプラクティス

1. **セキュリティ**
   - デフォルトで暗号化を有効化
   - 最小権限の原則に基づくIAMポリシー
   - VPCエンドポイント経由でのアクセス

2. **コスト最適化**
   - 適切なストレージクラスの選択
   - ライフサイクルポリシーの活用
   - 不要なバージョンの定期削除

3. **可用性**
   - クロスリージョンレプリケーション
   - バージョニングの有効化
   - 定期的なバックアップ

## 関連リソース

- [AWS S3 Documentation](https://docs.aws.amazon.com/s3/)
- [S3 Pricing](https://aws.amazon.com/s3/pricing/)
- [S3 Best Practices](https://docs.aws.amazon.com/AmazonS3/latest/userguide/optimizing-performance.html)
- [Terraform AWS Provider - S3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - バッチ処理と静的ファイル対応 |