# AWS Cognito Module

このモジュールは、AWS Cognitoを使用してユーザー認証・認可機能を提供するためのTerraformモジュールです。
t-hpサービスで使用されるGoogle OAuth連携とユーザー管理を想定して設計されています。

## 機能

- ユーザープール作成・管理
- Google OAuth連携設定
- MFA（多要素認証）対応
- パスワードポリシー管理
- トークン管理（アクセス・ID・リフレッシュトークン）
- カスタムドメイン設定

## 使用方法

### 基本的な使用例

```hcl
module "cognito" {
  source = "../../modules/cognito"

  environment = "staging"
  user_pool_name = "t-hp-users"
  client_name = "t-hp-client"
  domain_prefix = "t-hp-auth"
  
  # Google OAuth設定
  google_client_id = var.google_client_id
  google_client_secret = var.google_client_secret
  
  # URL設定
  callback_urls = ["https://staging.t-hp.com/auth/callback"]
  logout_urls = ["https://staging.t-hp.com/logout"]
  
  # トークン有効期限
  access_token_validity_minutes = 60
  id_token_validity_minutes = 60
  refresh_token_validity_days = 30
}
```

## セキュリティ機能

### 認証・認可
- **Google OAuth**: 外部IDプロバイダー連携
- **MFA対応**: 多要素認証機能
- **パスワードポリシー**: 強固なパスワード要件
- **トークン管理**: セキュアなトークンライフサイクル

### プライバシー保護
- **属性暗号化**: ユーザー情報の暗号化保存
- **アカウント復旧**: メール認証による安全な復旧
- **監査ログ**: アクセス履歴の記録

## 関連リソース

- [AWS Cognito Developer Guide](https://docs.aws.amazon.com/cognito/)
- [Cognito User Pools](https://docs.aws.amazon.com/cognito/latest/developerguide/cognito-user-identity-pools.html)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - Google OAuth認証対応 |