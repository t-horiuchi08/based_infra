# AWS WAF Module

このモジュールは、AWS WAF v2を使用してWebアプリケーションファイアウォール機能を提供するためのTerraformモジュールです。
t-hpサービス、t-sampleサービスで使用される多層セキュリティ対策を想定して設計されています。

## 機能

- AWS管理ルールセットによる包括的保護
- ALB/CloudFront対応のマルチスコープWAF
- 大容量ファイルアップロード対応
- レート制限・DDoS保護
- カスタムルール設定機能
- リアルタイム監視・ログ記録

## 使用方法

### 基本的な使用例

#### Staging環境
```hcl
module "waf" {
  source = "../../modules/waf"

  environment = "staging"
  
  # ALB設定
  ecs_app_alb_arn      = module.alb.app_alb_arn
  t_hp_front_alb_arn   = module.alb.t_hp_front_alb_arn
  t_hp_admin_alb_arn   = module.alb.t_hp_admin_alb_arn
  
  # カスタム設定
  admin_upload_paths = [
    "^/api/admin/upload",
    "^/api/cms/media",
    "^/upload/large-files"
  ]
  
  deploy_flg = true

  providers = {
    aws.us_east_1 = aws.us_east_1
  }
}
```

## 入力変数

| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `environment` | string | - | 環境名（staging, production） |
| `ecs_app_alb_arn` | string | - | メインアプリケーションALB ARN |
| `t_hp_front_alb_arn` | string | `""` | t-hp フロントALB ARN |
| `t_hp_admin_alb_arn` | string | `""` | t-hp 管理画面ALB ARN |
| `admin_upload_paths` | list(string) | デフォルトパス | 大容量アップロード許可パス |
| `deploy_flg` | bool | `false` | デプロイフラグ |

## セキュリティ機能

### AWS管理ルールセット
- **Common Rule Set**: 一般的な攻撃パターン防御
- **SQL Injection Protection**: SQLインジェクション攻撃防御
- **Known Bad Inputs**: 既知の悪意入力防御
- **PHP Rule Set**: PHP固有の攻撃防御
- **Anonymous IP List**: 匿名IPからのアクセス制御

### カスタムルール
- **Large File Upload**: 管理画面での大容量ファイル許可
- **Rate Limiting**: 異常なトラフィックの制限
- **Method-based Filtering**: HTTPメソッド制御

## 関連リソース

- [AWS WAF Developer Guide](https://docs.aws.amazon.com/waf/)
- [WAF Managed Rules](https://docs.aws.amazon.com/waf/latest/developerguide/aws-managed-rule-groups.html)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - マルチサービスWAF保護対応 |