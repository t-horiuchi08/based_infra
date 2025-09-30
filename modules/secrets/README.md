# AWS Secrets Manager Module

このモジュールは、AWS Secrets Managerを使用してアプリケーションの機密情報を安全に管理するためのTerraformモジュールです。
t-hpサービスで使用される各種API認証情報やデータベース接続情報を暗号化して保存することを想定して設計されています。

## 機能

- KMS暗号化による機密情報の安全な保存
- RDS認証情報の管理
- Google OAuth認証情報の管理
- DMK API認証情報の管理
- t-hp SSO JWT秘密鍵の管理
- 環境別のシークレット管理（staging/production）
- 自動ローテーション対応の基盤構築

## アーキテクチャ

### Secrets Manager構成
```
┌─────────────────────────────────────────────────────┐
│                  AWS Region                         │
│  ┌───────────────────────────────────────────────┐  │
│  │            KMS Key                            │  │
│  │     (Customer Managed Key)                    │  │
│  └───────────────────────────────────────────────┘  │
│                        │ Encryption                 │
│                        ▼                            │
│  ┌───────────────────────────────────────────────┐  │
│  │         AWS Secrets Manager                   │  │
│  │  ┌──────────────────┐ ┌─────────────────────┐ │  │
│  │  │  RDS Credentials │ │ Google OAuth Creds  │ │  │
│  │  │                  │ │                     │ │  │
│  │  │ • DB Name        │ │ • Client ID         │ │  │
│  │  │ • Username       │ │ • Client Secret     │ │  │
│  │  │ • Password       │ │ • Auth Token        │ │  │
│  │  │ • Writer Host    │ │ • Redirect URI      │ │  │
│  │  │ • Reader Host    │ │                     │ │  │
│  │  └──────────────────┘ └─────────────────────┘ │  │
│  │  ┌─────────────────┐ ┌─────────────────────┐  │  │
│  │  │  DMK API Creds  │ │  t-hp SSO Creds     │  │  │
│  │  │                 │ │                     │  │  │
│  │  │ • Endpoint      │ │ • JWT Secret        │  │  │
│  │  │ • User ID       │ │                     │  │  │
│  │  │ • Password      │ │                     │  │  │
│  │  └─────────────────┘ └─────────────────────┘  │  │
│  └───────────────────────────────────────────────┘  │
│                        │ Access via IAM             │
│                        ▼                            │
│  ┌───────────────────────────────────────────────┐  │
│  │              ECS Tasks                        │  │
│  │  ┌─────────────┐ ┌─────────────┐ ┌──────────┐ │  │
│  │  │   t-hp      │ │   t-hp      │ │   API    │ │  │
│  │  │   Front     │ │   Admin     │ │ Backend  │ │  │
│  │  └─────────────┘ └─────────────┘ └──────────┘ │  │
│  └───────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────┘
```

### セキュリティアーキテクチャ
```
┌─────────────────────────────────────────────────────┐
│                 Security Layers                     │
│  ┌───────────────────────────────────────────────┐  │
│  │              IAM Policies                     │  │
│  │  ┌─────────────────────────────────────────┐  │  │
│  │  │   Principle of Least Privilege          │  │  │
│  │  │   • Task Roles                          │  │  │
│  │  │   • Service-specific Access             │  │  │
│  │  └─────────────────────────────────────────┘  │  │
│  └───────────────────────────────────────────────┘  │
│                        │                            │
│                        ▼                            │
│  ┌───────────────────────────────────────────────┐  │
│  │            KMS Encryption                     │  │
│  │  ┌─────────────────────────────────────────┐  │  │
│  │  │   Customer Managed Key                  │  │  │
│  │  │   • 30-day deletion window              │  │  │
│  │  │   • Key rotation enabled                │  │  │
│  │  └─────────────────────────────────────────┘  │  │
│  └───────────────────────────────────────────────┘  │
│                        │                            │
│                        ▼                            │
│  ┌───────────────────────────────────────────────┐  │
│  │           Network Security                    │  │
│  │  ┌─────────────────────────────────────────┐  │  │
│  │  │   VPC-only Access                       │  │  │
│  │  │   • Private Subnets                     │  │  │
│  │  │   • Security Groups                     │  │  │
│  │  └─────────────────────────────────────────┘  │  │
│  └───────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────┘
```

## 使用方法

### 基本的な使用例

#### Production環境
```hcl
module "secrets" {
  source = "../../modules/secrets"

  environment = "production"

  # RDS認証情報
  db_name             = "production_db"
  db_master_username  = var.db_master_username
  db_master_password  = var.db_master_password
  db_writer_host      = module.rds.cluster_endpoint
  db_reader_host      = module.rds.cluster_reader_endpoint

  # Google OAuth認証情報
  google_client_id     = var.google_client_id
  google_client_secret = var.google_client_secret
  google_auth          = var.google_auth
  google_redirect_uri  = var.google_redirect_uri

  # DMK API認証情報
  dmk_endpoint           = var.dmk_endpoint
  dmk_api_user_id       = var.dmk_api_user_id
  dmk_api_user_password = var.dmk_api_user_password

  # t-hp SSO認証情報
  t_hp_sso_jwt_secret = var.t_hp_sso_jwt_secret
}
```

#### Staging環境
```hcl
module "secrets" {
  source = "../../modules/secrets"

  environment = "staging"

  # RDS認証情報
  db_name             = "staging_db"
  db_master_username  = var.db_master_username
  db_master_password  = var.db_master_password
  db_writer_host      = module.rds.cluster_endpoint
  db_reader_host      = module.rds.cluster_reader_endpoint

  # Google OAuth認証情報
  google_client_id     = var.google_client_id_staging
  google_client_secret = var.google_client_secret_staging
  google_auth          = var.google_auth_staging
  google_redirect_uri  = var.google_redirect_uri_staging

  # DMK API認証情報
  dmk_endpoint           = var.dmk_endpoint_staging
  dmk_api_user_id       = var.dmk_api_user_id_staging
  dmk_api_user_password = var.dmk_api_user_password_staging

  # t-hp SSO認証情報
  t_hp_sso_jwt_secret = var.t_hp_sso_jwt_secret_staging
}
```

### ECSタスク定義での使用例

```json
{
  "family": "t-hp-app",
  "taskRoleArn": "arn:aws:iam::123456789012:role/ecs-task-role",
  "containerDefinitions": [
    {
      "name": "app",
      "image": "your-app:latest",
      "secrets": [
        {
          "name": "DB_CREDENTIALS",
          "valueFrom": "arn:aws:secretsmanager:ap-northeast-1:123456789012:secret:production-rds-credentials-v2"
        },
        {
          "name": "GOOGLE_OAUTH_CREDENTIALS",
          "valueFrom": "arn:aws:secretsmanager:ap-northeast-1:123456789012:secret:production-google-client-credential-v2"
        }
      ]
    }
  ]
}
```

### IAMポリシーの設定例

```hcl
# ECSタスクロール用のポリシー
data "aws_iam_policy_document" "ecs_secrets_policy" {
  statement {
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue"
    ]
    resources = [
      module.secrets.rds_credentials_arn,
      module.secrets.google_client_credentials_version_arn,
      module.secrets.dmk_api_credentials_version_arn,
      module.secrets.t_hp_sso_credentials_version_arn
    ]
  }

  statement {
    effect = "Allow"
    actions = [
      "kms:Decrypt"
    ]
    resources = [
      "arn:aws:kms:ap-northeast-1:123456789012:key/*"
    ]
    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["secretsmanager.ap-northeast-1.amazonaws.com"]
    }
  }
}
```

## 入力変数

| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `environment` | string | - | 環境名（staging, production） |
| `db_name` | string | - | RDSデータベース名（機密情報） |
| `db_master_username` | string | - | RDSマスターユーザー名（機密情報） |
| `db_master_password` | string | - | RDSマスターパスワード（機密情報） |
| `db_writer_host` | string | - | RDSライターエンドポイント（機密情報） |
| `db_reader_host` | string | - | RDSリーダーエンドポイント（機密情報） |
| `google_client_id` | string | - | Google OAuthクライアントID（機密情報） |
| `google_client_secret` | string | - | Google OAuthクライアントシークレット（機密情報） |
| `google_auth` | string | - | Google認証トークン（機密情報） |
| `google_redirect_uri` | string | - | Google OAuthリダイレクトURI（機密情報） |
| `dmk_endpoint` | string | - | DMK APIエンドポイント（機密情報） |
| `dmk_api_user_id` | string | - | DMK APIユーザーID（機密情報） |
| `dmk_api_user_password` | string | - | DMK APIユーザーパスワード（機密情報） |
| `t_hp_sso_jwt_secret` | string | - | t-hp SSO JWT秘密鍵（機密情報） |

## 出力値

| 出力名 | 説明 |
|--------|------|
| `rds_credentials_arn` | RDS認証情報シークレットのARN |
| `rds_credentials_version_id` | RDS認証情報シークレットバージョンID |
| `rds_credentials_version_arn` | RDS認証情報シークレットバージョンARN |
| `rds_credentials_version_secret_string` | RDS認証情報シークレット文字列 |
| `google_client_credentials_version_arn` | Google OAuth認証情報シークレットバージョンARN |
| `google_client_credentials_version_secret_string` | Google OAuth認証情報シークレット文字列 |
| `dmk_api_credentials_version_arn` | DMK API認証情報シークレットバージョンARN |
| `t_hp_sso_credentials_version_arn` | t-hp SSO認証情報シークレットバージョンARN |
| `t_hp_sso_credentials_version_secret_string` | t-hp SSO認証情報シークレット文字列 |

## セキュリティ機能

### 暗号化
- **KMS暗号化**: カスタマー管理キーによる暗号化
- **転送時暗号化**: HTTPS/TLS 1.2以上
- **アクセス制御**: IAMポリシーによる詳細な権限管理

### アクセス制御
- **最小権限の原則**: 必要最小限の権限のみ付与
- **環境分離**: Staging/Production環境の完全分離
- **監査ログ**: CloudTrailによるアクセス履歴記録

### セキュリティベストプラクティス
- シークレット名にバージョン番号を含める（例：-v2）
- KMSキーの削除保護期間：30日
- すべての機密変数にsensitive属性を設定

## パフォーマンス最適化

### キャッシュ戦略
- ECSタスク内でのシークレット値のメモリキャッシュ
- 適切なキャッシュTTL設定（推奨：15-30分）
- 秘密情報の定期的な更新

### API呼び出し最適化
```python
# Python例：効率的なシークレット取得
import boto3
import json
from functools import lru_cache

@lru_cache(maxsize=10)
def get_secret(secret_arn):
    client = boto3.client('secretsmanager')
    response = client.get_secret_value(SecretId=secret_arn)
    return json.loads(response['SecretString'])

# 使用例
db_credentials = get_secret(os.environ['DB_CREDENTIALS_ARN'])
```

## 監視・アラート

### CloudWatchメトリクス
- Secrets Manager API呼び出し回数
- 認証失敗回数
- アクセス異常パターン

### 推奨アラート設定
```hcl
# シークレットアクセス異常検知
resource "aws_cloudwatch_metric_alarm" "secrets_access_anomaly" {
  alarm_name          = "${var.environment}-secrets-access-anomaly"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "GetSecretValue"
  namespace           = "AWS/SecretsManager"
  period              = "300"
  statistic           = "Sum"
  threshold           = "100"
  alarm_description   = "Secrets Manager access anomaly detected"

  dimensions = {
    SecretName = aws_secretsmanager_secret.rds_credentials.name
  }
}
```

### ログ監視
- CloudTrail：API呼び出し監視
- VPC Flow Logs：ネットワークアクセス監視
- ECS ログ：アプリケーションレベルの監視

## コスト見積もり

### Secrets Manager料金
- **シークレット保存料金**: $0.40/月/シークレット
- **API呼び出し料金**: $0.05/10,000回

### 環境別コスト見積もり

#### Production環境（4シークレット）
- **シークレット保存**: $1.60/月
- **API呼び出し**: $2-5/月（推定）
- **KMS**: $1/月（キー維持費）
- **合計**: 約$5-8/月

#### Staging環境（4シークレット）
- **シークレット保存**: $1.60/月
- **API呼び出し**: $1-2/月（推定）
- **KMS**: $1/月（キー維持費）
- **合計**: 約$4-5/月

### コスト最適化のヒント
- 不要なシークレットの定期的な削除
- APIキャッシュ戦略の実装
- 開発環境での共有シークレット使用

## トラブルシューティング

### よくある問題と解決方法

#### 1. アクセス拒否エラー
```bash
# エラー例
An error occurred (AccessDenied) when calling the GetSecretValue operation

# 解決方法
1. IAMロールの権限確認
2. KMS権限の確認
3. セキュリティグループの確認
```

#### 2. シークレットが見つからない
```bash
# シークレット一覧確認
aws secretsmanager list-secrets --region ap-northeast-1

# 特定のシークレット詳細確認
aws secretsmanager describe-secret --secret-id your-secret-name
```

#### 3. KMS復号化エラー
```bash
# KMSキー確認
aws kms describe-key --key-id your-kms-key-id

# KMS権限確認
aws kms get-key-policy --key-id your-kms-key-id --policy-name default
```

### デバッグコマンド
```bash
# シークレット値の取得テスト
aws secretsmanager get-secret-value \
  --secret-id production-rds-credentials-v2 \
  --region ap-northeast-1

# ECSタスクからのアクセステスト
aws ecs describe-tasks --cluster your-cluster --tasks your-task-arn
```

## ベストプラクティス

### シークレット管理
1. **環境分離**: 環境ごとに異なるシークレットを使用
2. **定期的なローテーション**: 90日ごとのパスワード変更
3. **最小権限**: 必要最小限のアクセス権限のみ付与
4. **監査**: 定期的なアクセスログの確認

### セキュリティ
1. **暗号化**: 保存時・転送時の暗号化を必須
2. **ネットワーク分離**: プライベートサブネットでの使用
3. **バックアップ**: シークレットの安全なバックアップ
4. **災害復旧**: 別リージョンでのシークレット複製

### 運用
1. **モニタリング**: 異常なアクセスパターンの監視
2. **アラート**: 重要なイベントの即座通知
3. **ドキュメント**: シークレットの用途と責任者の明記
4. **自動化**: Terraformによるインフラコード化

## 関連リソース

### AWS Documentation
- [AWS Secrets Manager User Guide](https://docs.aws.amazon.com/secretsmanager/)
- [AWS KMS Developer Guide](https://docs.aws.amazon.com/kms/)
- [IAM Best Practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)

### Terraform Documentation
- [AWS Provider - Secrets Manager](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret)
- [AWS Provider - KMS](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key)

### セキュリティ参考資料
- [OWASP Secrets Management Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Secrets_Management_Cheat_Sheet.html)
- [AWS Security Best Practices](https://aws.amazon.com/architecture/security-identity-compliance/)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - t-hpサービス機密情報管理対応 |