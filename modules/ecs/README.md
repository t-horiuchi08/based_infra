# ECS Module

このモジュールは、AWS Elastic Container Service (ECS) を使用したコンテナオーケストレーション環境を構築・管理するためのTerraformモジュールです。
複数のアプリケーション（メインアプリ、T-Pocket、T-HP）をFargate上で実行し、スケーラブルで管理しやすいコンテナ基盤を提供します。

## 機能

- ECS Fargate クラスターの作成
- 複数アプリケーション用タスク定義の管理
- ECSサービスの設定と自動スケーリング
- CloudWatch Logsによるログ管理
- IAMロールによる権限管理
- Secrets Managerとの連携による機密情報管理

## アーキテクチャ

### ECSクラスター構成
```
┌────────────────────────────────────────────────────────────────┐
│                        ECS Cluster (Fargate)                   │
│                                                                │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │                      Task Definitions                   │   │
│  │                                                         │   │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐   │   │
│  │  │ Main App     │  │  T-Pocket    │  │  T-HP        │   │   │
│  │  │ ┌──────────┐ │  │ ┌──────────┐ │  │ ┌──────────┐ │   │   │
│  │  │ │   PHP    │ │  │ │   PHP    │ │  │ │  Admin   │ │   │   │
│  │  │ └──────────┘ │  │ └──────────┘ │  │ └──────────┘ │   │   │
│  │  │ ┌──────────┐ │  │ ┌──────────┐ │  │ ┌──────────┐ │   │   │
│  │  │ │  Nginx   │ │  │ │  Nginx   │ │  │ │  Front   │ │   │   │
│  │  │ └──────────┘ │  │ └──────────┘ │  │ └──────────┘ │   │   │
│  │  └──────────────┘  └──────────────┘  └──────────────┘   │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │                      ECS Services                       │   │
│  │                                                         │   │
│  │  ┌──────────────────────────────────────────────────┐   │   │
│  │  │  Service: main-app                               │   │   │
│  │  │  ├─ Task Count: 2 (Production) / 1 (Staging)     │   │   │
│  │  │  ├─ Load Balancer: ALB Target Group              │   │   │
│  │  │  └─ Auto Scaling: Enabled                        │   │   │
│  │  └──────────────────────────────────────────────────┘   │   │
│  │                                                         │   │
│  │  ┌──────────────────────────────────────────────────┐   │   │
│  │  │  Service: t-pocket                               │   │   │
│  │  │  ├─ Task Count: 1                                │   │   │
│  │  │  └─ Load Balancer: ALB Target Group              │   │   │
│  │  └──────────────────────────────────────────────────┘   │   │
│  │                                                         │   │
│  │  ┌──────────────────────────────────────────────────┐   │   │
│  │  │  Service: t-hp-admin / t-hp-front                │   │   │
│  │  │  ├─ Task Count: 1 each                           │   │   │
│  │  │  └─ Load Balancer: ALB Target Groups             │   │   │
│  │  └──────────────────────────────────────────────────┘   │   │
│  └─────────────────────────────────────────────────────────┘   │
└────────────────────────────────────────────────────────────────┘
```

### タスク構成詳細
```
┌──────────────────────────────────────────────────────────────┐
│                     Task Configuration                       │
│                                                              │
│  Main Application Task:                                      │
│  ┌─────────────────────────────────────────────────────┐     │
│  │  Container 1: PHP Application                       │     │
│  │  ├─ CPU: 256 (staging) / 512 (production)           │     │
│  │  ├─ Memory: 512 MB (staging) / 1024 MB (production) │     │
│  │  ├─ Port: 9000 (FastCGI)                            │     │
│  │  └─ Logs: CloudWatch Logs                           │     │
│  │                                                     │     │
│  │  Container 2: Nginx Web Server                      │     │
│  │  ├─ CPU: 256                                        │     │
│  │  ├─ Memory: 512 MB                                  │     │
│  │  ├─ Port: 80 (HTTP)                                 │     │
│  │  └─ Depends On: PHP Container                       │     │
│  └─────────────────────────────────────────────────────┘     │
└──────────────────────────────────────────────────────────────┘
```

## 使用方法

### 基本的な使用例

#### Production環境
```hcl
module "ecs" {
  source = "../../modules/ecs"

  environment = "production"
  
  # クラスター設定
  cluster_name = "production-cluster"
  
  # ネットワーク設定
  private_subnet_ids = ["subnet-xxx", "subnet-yyy"]
  
  # セキュリティグループ
  ecs_security_group_id = "sg-ecs123"
  alb_security_group_id = "sg-alb123"
  
  # タスク定義 - メインアプリケーション
  main_app_config = {
    cpu    = "512"
    memory = "1024"
    desired_count = 2
    
    php_image = "123456789.dkr.ecr.ap-northeast-1.amazonaws.com/app:latest"
    nginx_image = "123456789.dkr.ecr.ap-northeast-1.amazonaws.com/nginx:latest"
    
    environment_variables = {
      APP_ENV = "production"
      APP_URL = "https://example.com"
      DB_HOST = "rds-endpoint.amazonaws.com"
    }
  }
  
  # ターゲットグループ
  target_group_arn = "arn:aws:elasticloadbalancing:..."
}
```

#### Staging環境
```hcl
module "ecs" {
  source = "../../modules/ecs"

  environment = "staging"
  
  # クラスター設定
  cluster_name = "staging-cluster"
  
  # ネットワーク設定
  private_subnet_ids = ["subnet-xxx"]
  
  # タスク定義 - 軽量構成
  main_app_config = {
    cpu    = "256"
    memory = "512"
    desired_count = 1
    
    php_image = "123456789.dkr.ecr.ap-northeast-1.amazonaws.com/app:staging"
    nginx_image = "123456789.dkr.ecr.ap-northeast-1.amazonaws.com/nginx:staging"
  }
}
```

## 入力変数

### 基本設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `environment` | string | - | 環境名（staging, production） |
| `ecs_cluster_name` | string | - | ECSクラスター名 |
| `private_subnet_ids` | list(string) | - | タスク実行用プライベートサブネットID |

### セキュリティ設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `ecs_app_security_group_id` | string | - | メインアプリ用セキュリティグループID |
| `ecs_batch_security_group_id` | string | - | バッチ処理用セキュリティグループID |
| `ecs_t_pocket_security_group_id` | string | - | T-Pocket用セキュリティグループID |
| `t_hp_admin_ecs_security_group_id` | string | - | T-HP Admin用セキュリティグループID |
| `t_hp_front_ecs_security_group_id` | string | - | T-HP Front用セキュリティグループID |

### アプリケーション設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `app_image_url` | string | - | アプリケーションコンテナイメージURL |
| `nginx_image_url` | string | - | NginxコンテナイメージURL |
| `app_cpu` | string | `"256"` | アプリケーションCPU単位 |
| `app_memory` | string | `"512"` | アプリケーションメモリ（MB） |
| `nginx_cpu` | string | `"256"` | Nginx CPU単位 |
| `nginx_memory` | string | `"512"` | Nginxメモリ（MB） |
| `desired_count` | number | `1` | サービスのタスク数 |

### データベース接続
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `db_host` | string | - | データベースホスト |
| `db_name` | string | - | データベース名 |
| `db_username` | string | - | データベースユーザー名 |
| `db_password_secret_arn` | string | - | データベースパスワードのSecrets Manager ARN |

### 環境変数
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `app_url` | string | - | アプリケーションURL |
| `admin_domain` | string | - | 管理者ドメイン |
| `mail_host` | string | - | メールサーバーホスト |
| `mail_username` | string | - | メールユーザー名 |
| `redis_host` | string | - | Redisホスト |
| `redis_auth_token` | string | - | Redis認証トークン |

## 出力値

| 出力名 | 説明 |
|--------|------|
| `ecs_cluster_id` | ECSクラスターID |
| `ecs_cluster_name` | ECSクラスター名 |
| `ecs_cluster_arn` | ECSクラスターARN |
| `main_service_name` | メインアプリケーションサービス名 |
| `main_service_arn` | メインアプリケーションサービスARN |
| `main_task_definition_arn` | メインタスク定義ARN |
| `main_task_definition_family` | メインタスク定義ファミリー |
| `main_task_definition_revision` | メインタスク定義リビジョン |

## セキュリティ機能

### IAMロール管理
```hcl
# タスク実行ロール
- ECRからのイメージ取得
- CloudWatch Logsへのログ送信
- Secrets Managerからの機密情報取得

# タスクロール
- S3バケットへのアクセス
- SESによるメール送信
- その他アプリケーションに必要な権限
```

### ネットワークセキュリティ
- プライベートサブネットでの実行
- セキュリティグループによる厳格なポート制御
- VPCエンドポイント経由でのAWSサービスアクセス

### 機密情報管理
- Secrets Managerによるデータベースパスワード管理
- 環境変数の適切な分離
- 認証トークンの安全な保管

## パフォーマンス最適化

### リソース設定ガイドライン
| アプリケーション | 環境 | CPU | Memory | 推奨タスク数 |
|----------------|------|-----|---------|------------|
| メインアプリ | Production | 512 | 1024 MB | 2-4 |
| メインアプリ | Staging | 256 | 512 MB | 1 |
| T-Pocket | All | 256 | 512 MB | 1-2 |
| T-HP Admin | All | 256 | 512 MB | 1 |
| T-HP Front | All | 256 | 512 MB | 1-2 |

### オートスケーリング設定
```hcl
# CPU使用率ベースのスケーリング
resource "aws_appautoscaling_policy" "ecs_scaling" {
  policy_type = "TargetTrackingScaling"
  
  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value = 70.0
  }
}
```

## 監視・ログ

### CloudWatch Logs
- ログストリーム: タスクID別に自動作成
- 保持期間: デフォルト30日（カスタマイズ可能）
- ログレベル: アプリケーションで設定可能

### メトリクス監視
```bash
# CPU使用率の確認
aws cloudwatch get-metric-statistics \
  --namespace AWS/ECS \
  --metric-name CPUUtilization \
  --dimensions Name=ServiceName,Value=main-app-service \
  --start-time 2024-09-17T00:00:00Z \
  --end-time 2024-09-17T23:59:59Z \
  --period 300 \
  --statistics Average
```

## 料金見積もり

### Fargate料金（東京リージョン）

#### Production環境
| リソース | 構成 | 月額料金 |
|----------|------|----------|
| メインアプリ | 0.5 vCPU × 1GB × 2タスク | 約5,400円 |
| T-Pocket | 0.25 vCPU × 0.5GB × 1タスク | 約1,350円 |
| T-HP (Admin+Front) | 0.25 vCPU × 0.5GB × 2タスク | 約2,700円 |
| **合計** | | **約9,450円** |

#### Staging環境
| リソース | 構成 | 月額料金 |
|----------|------|----------|
| メインアプリ | 0.25 vCPU × 0.5GB × 1タスク | 約1,350円 |
| T-Pocket | 0.25 vCPU × 0.5GB × 1タスク | 約1,350円 |
| T-HP (Admin+Front) | 0.25 vCPU × 0.5GB × 2タスク | 約2,700円 |
| **合計** | | **約5,400円** |

## トラブルシューティング

### タスクが起動しない
1. CloudWatch Logsでエラーメッセージ確認
2. タスクロールの権限確認
3. セキュリティグループの設定確認
4. サブネットのルーティング確認

### メモリ不足エラー
1. タスク定義のメモリ設定確認
2. アプリケーションのメモリ使用量分析
3. メモリリークの調査
4. タスクサイズの増加を検討

### デプロイメント失敗
```bash
# サービスの状態確認
aws ecs describe-services \
  --cluster cluster-name \
  --services service-name

# タスクの失敗理由確認
aws ecs describe-tasks \
  --cluster cluster-name \
  --tasks task-arn
```

## CI/CDパイプライン連携

### ECRへのイメージプッシュ
```bash
# ログイン
aws ecr get-login-password --region ap-northeast-1 | \
  docker login --username AWS --password-stdin \
  123456789.dkr.ecr.ap-northeast-1.amazonaws.com

# イメージのビルドとプッシュ
docker build -t app:latest .
docker tag app:latest 123456789.dkr.ecr.ap-northeast-1.amazonaws.com/app:latest
docker push 123456789.dkr.ecr.ap-northeast-1.amazonaws.com/app:latest
```

### Blue/Greenデプロイメント
```hcl
# CodeDeployとの連携設定例
resource "aws_codedeploy_deployment_group" "ecs" {
  deployment_config_name = "CodeDeployDefault.ECSAllAtOnce"
  
  blue_green_deployment_config {
    terminate_blue_instances_on_deployment_success {
      action = "TERMINATE"
      termination_wait_time_in_minutes = 5
    }
  }
}
```

## ベストプラクティス

1. **タスク定義の管理**
   - 環境変数と機密情報の分離
   - 適切なヘルスチェック設定
   - リソース制限の明確な設定

2. **デプロイメント戦略**
   - ローリングアップデートの使用
   - 適切なヘルスチェック猶予期間
   - Blue/Greenデプロイメントの検討

3. **コスト最適化**
   - Fargate Spotの活用（開発環境）
   - 適切なタスクサイズの選定
   - 不要な時間帯のタスク停止

## 関連リソース

- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [Fargate Pricing](https://aws.amazon.com/fargate/pricing/)
- [ECS Best Practices Guide](https://docs.aws.amazon.com/AmazonECS/latest/bestpracticesguide/)
- [Terraform AWS Provider - ECS](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_cluster)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - マルチアプリケーション対応 |