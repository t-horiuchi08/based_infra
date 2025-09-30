# ElastiCache Redis Module

このモジュールは、AWS ElastiCache Redis クラスターを作成・管理するためのTerraformモジュールです。
t-hpサービスのビットマップファセット検索機能で使用することを想定して設計されています。

## 機能

- Redis 7.x レプリケーショングループの作成
- 高可用性構成（Multi-AZ、自動フェイルオーバー）
- セキュリティ強化（暗号化、認証トークン）
- CloudWatchログ統合
- パフォーマンス監視アラーム
- 自動バックアップ設定

## アーキテクチャ

### Production環境（Multi-AZ構成）
```
┌───────────────────────────────────────────┐
│                    VPC                    │
│  ┌─────────────────┐ ┌─────────────────┐  │
│  │  Private Subnet │ │  Private Subnet │  │
│  │      AZ-A       │ │      AZ-C       │  │
│  │                 │ │                 │  │
│  │  ┌───────────┐  │ │  ┌───────────┐  │  │
│  │  │  Primary  │  │ │  │  Replica  │  │  │
│  │  │   Redis   │◄─┼─┼──┤   Redis   │  │  │
│  │  │   Node    │  │ │  │   Node    │  │  │
│  │  └───────────┘  │ │  └───────────┘  │  │
│  └─────────────────┘ └─────────────────┘  │
└───────────────────────────────────────────┘
```

### Staging環境（Single-AZ構成）
```
┌─────────────────────────────────────────┐
│                VPC                      │
│  ┌─────────────────┐                    │
│  │  Private Subnet │                    │
│  │      AZ-A       │                    │
│  │                 │                    │
│  │  ┌───────────┐  │                    │
│  │  │  Single   │  │                    │
│  │  │   Redis   │  │                    │
│  │  │   Node    │  │                    │
│  │  └───────────┘  │                    │
│  └─────────────────┘                    │
└─────────────────────────────────────────┘
```

## 使用方法

### 基本的な使用例

#### Production環境（高可用性構成）
```hcl
module "elasticache" {
  source = "../../modules/elasticache"

  environment                = "production"
  private_subnet_ids         = ["subnet-12345", "subnet-67890"]
  redis_security_group_id    = "sg-abcdef123"
  node_type                  = "cache.t3.small"
  num_cache_clusters         = 2
  auth_token                 = "your-secure-auth-token"
  automatic_failover_enabled = true
  multi_az_enabled          = true
}
```

#### Staging環境（Single-AZ構成）
```hcl
module "elasticache" {
  source = "../../modules/elasticache"

  environment                = "staging"
  private_subnet_ids         = ["subnet-12345"]
  redis_security_group_id    = "sg-abcdef123"
  node_type                  = "cache.t3.small"
  num_cache_clusters         = 1
  auth_token                 = "your-secure-auth-token"
  automatic_failover_enabled = false
  multi_az_enabled          = false
}
```

### セキュリティグループの設定

ElastiCacheにアクセスするECSタスク用のセキュリティグループでは、以下のように設定してください：

```hcl
resource "aws_security_group" "redis_security_group" {
  name   = "${var.environment}-redis-sg"
  vpc_id = var.vpc_id

  ingress {
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [
      aws_security_group.ecs_app_security_group.id,
      aws_security_group.t_hp_front_ecs_security_group.id,
      aws_security_group.t_hp_admin_ecs_security_group.id
    ]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.environment}-redis-sg"
  }
}
```

## 入力変数

| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `environment` | string | - | 環境名（staging, production） |
| `private_subnet_ids` | list(string) | - | ElastiCache用プライベートサブネットIDのリスト |
| `redis_security_group_id` | string | - | Redisクラスター用セキュリティグループID |
| `node_type` | string | `cache.t3.small` | ElastiCacheノードタイプ |
| `num_cache_clusters` | number | `2` | レプリケーショングループ内のキャッシュクラスター数 |
| `auth_token` | string | - | Redis認証トークン（機密情報） |
| `snapshot_retention_limit` | number | `7` | 自動スナップショット保持日数 |
| `snapshot_window` | string | `12:00-14:00` | 自動スナップショット実行時間（UTC） |
| `maintenance_window` | string | `fri:17:00-fri:18:00` | メンテナンス実行時間（UTC） |
| `automatic_failover_enabled` | bool | `true` | 自動フェイルオーバー有効化 |
| `multi_az_enabled` | bool | `true` | Multi-AZ配置有効化 |
| `log_retention_days` | number | `14` | CloudWatchログ保持日数 |
| `alarm_actions` | list(string) | `[]` | アラーム発生時の通知先ARNリスト |

## 出力値

| 出力名 | 説明 |
|--------|------|
| `redis_endpoint` | Redisプライマリエンドポイント |
| `redis_reader_endpoint` | Redisリーダーエンドポイント |
| `redis_port` | Redisポート番号 |
| `redis_auth_token` | Redis認証トークン（機密情報） |
| `redis_replication_group_id` | RedisレプリケーショングループID |
| `redis_subnet_group_name` | Redisサブネットグループ名 |
| `redis_cloudwatch_log_group_name` | CloudWatchロググループ名 |

## セキュリティ機能

### 暗号化
- **保存時暗号化**: 有効
- **転送時暗号化**: 有効
- **認証トークン**: 必須設定

### ネットワークセキュリティ
- プライベートサブネットに配置
- セキュリティグループによるアクセス制御
- VPC内部からのみアクセス可能

## 監視・アラート

### CloudWatchメトリクス
以下のメトリクスに対してアラームを設定：
- CPU使用率（閾値: 80%）
- メモリ使用率（閾値: 85%）

### ログ
- Redis Slow Logを自動的にCloudWatch Logsに出力
- ログ保持期間はカスタマイズ可能

## バックアップ・復旧

### 自動バックアップ
- 毎日自動スナップショット作成
- デフォルト保持期間: 7日間
- バックアップ時間: 12:00-14:00 UTC（日本時間 21:00-23:00）

### メンテナンス
- 週次メンテナンス時間: 金曜日 17:00-18:00 UTC（日本時間 土曜日 02:00-03:00）
- 自動パッチ適用
- Production環境: Multi-AZ構成によりサービス継続性を確保
- Staging環境: Single-AZ構成のため、メンテナンス中は一時的にサービス停止

## 料金見積もり

### Production環境（Multi-AZ構成 - t3.small × 2ノード）
- **東京リージョン**: 約6,000-7,000円/月
- **内訳**:
  - ノード料金: 約5,700円/月
  - バックアップストレージ: 約100-500円/月
  - データ転送: 約200-800円/月

### Staging環境（Single-AZ構成 - t3.small × 1ノード）
- **東京リージョン**: 約3,000-3,500円/月
- **内訳**:
  - ノード料金: 約2,850円/月
  - バックアップストレージ: 約100-500円/月
  - データ転送: 約50-200円/月

### 環境別コスト比較
| 環境 | 構成 | 月額料金 | 可用性 |
|------|------|----------|--------|
| Production | Multi-AZ (2ノード) | 約6,000-7,000円 | 高可用性 |
| Staging | Single-AZ (1ノード) | 約3,000-3,500円 | 検証用 |

### さらなるコスト最適化
検証環境でより低コストにする場合：
```hcl
# より小さなノードタイプ
node_type = "cache.t3.micro"  # 約1,500円/月
```

## トラブルシューティング

### 接続エラー
1. セキュリティグループの設定確認
2. サブネットルーティング確認
3. 認証トークンの確認

### パフォーマンス問題
1. CloudWatchメトリクスでCPU・メモリ使用率確認
2. 接続数の確認
3. ノードタイプのスケールアップ検討

### ログ確認
```bash
# CloudWatch Logsでスローログ確認
aws logs describe-log-groups --log-group-name-prefix "/aws/elasticache/redis"
```

## 関連リソース

- [AWS ElastiCache Documentation](https://docs.aws.amazon.com/elasticache/)
- [Redis Documentation](https://redis.io/documentation)
- [Terraform AWS Provider - ElastiCache](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/elasticache_replication_group)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - t-hpビットマップファセット検索対応 |
