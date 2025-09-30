# RDS Aurora Module

このモジュールは、AWS RDS Aurora MySQL クラスターを作成・管理するためのTerraformモジュールです。
高可用性と高パフォーマンスを実現するマネージドデータベースサービスを提供し、アプリケーションのデータ永続化層を構築します。

## 機能

- Aurora MySQL クラスターの作成
- プライマリ・リードレプリカインスタンスの管理
- 自動バックアップとポイントインタイムリカバリ
- パラメータグループによる詳細設定
- 拡張モニタリングの有効化
- Secrets Managerによる認証情報管理
- Multi-AZ配置による高可用性（Production環境）

## アーキテクチャ

### Production環境（Multi-AZ構成）
```
┌──────────────────────────────────────────────────────────────┐
│                     Aurora Cluster                           │
│                                                              │
│  ┌────────────────────────────────────────────────────────┐  │
│  │              Cluster Endpoint (Writer)                 │  │
│  │            aurora-cluster.xxx.amazonaws.com            │  │
│  └────────────────────────┬───────────────────────────────┘  │
│                            │                                 │
│  ┌──────────────┐         │         ┌──────────────┐         │
│  │              │◀────────┴────────▶│              │         │
│  │   Primary    │                   │    Read      │         │
│  │   Instance   │  Async Replication│   Replica    │         │
│  │   (AZ-A)     │──────────────────▶│   (AZ-C)     │         │
│  │              │                   │              │         │
│  └──────────────┘                   └──────────────┘         │
│         │                                   │                │
│         └───────────────┬───────────────────┘                │
│                         │                                    │
│  ┌────────────────────────────────────────────────────────┐  │
│  │             Reader Endpoint (Load Balanced)            │  │
│  │          aurora-cluster.xxx.amazonaws.com-ro           │  │
│  └────────────────────────────────────────────────────────┘  │
│                                                              │
│  Features:                                                   │
│  • Automatic Failover (< 30 seconds)                         │
│  • Cross-AZ Replication                                      │
│  • Storage Auto-Scaling (10GB - 128TB)                       │
│  • Automated Backups (7 days retention)                      │
└──────────────────────────────────────────────────────────────┘
```

### Staging環境（Single-AZ構成）
```
┌──────────────────────────────────────────────────────────────┐
│                     Aurora Cluster                           │
│                                                              │
│  ┌────────────────────────────────────────────────────────┐  │
│  │            Cluster Endpoint (Read/Write)               │  │
│  │            aurora-cluster.xxx.amazonaws.com            │  │
│  └────────────────────────┬───────────────────────────────┘  │
│                           │                                  │
│                   ┌──────────────┐                           │
│                   │              │                           │
│                   │   Primary    │                           │
│                   │   Instance   │                           │
│                   │   (AZ-A)     │                           │
│                   │              │                           │
│                   └──────────────┘                           │
│                                                              │
│  Features:                                                   │
│  • Single Instance Configuration                             │
│  • Storage Auto-Scaling (10GB - 128TB)                       │
│  • Automated Backups (7 days retention)                      │
│  • Cost Optimized                                            │
└──────────────────────────────────────────────────────────────┘
```

## 使用方法

### 基本的な使用例

#### Production環境（高可用性構成）
```hcl
module "rds" {
  source = "../../modules/rds"

  environment = "production"
  
  # クラスター設定
  cluster_identifier = "production-aurora-cluster"
  engine_version     = "8.0.mysql_aurora.3.02.0"
  
  # インスタンス設定
  instance_class = "db.t4g.medium"
  instance_count = 2  # プライマリ + リードレプリカ
  
  # ネットワーク設定
  subnet_ids = ["subnet-xxx", "subnet-yyy"]
  vpc_security_group_ids = ["sg-rds123"]
  
  # データベース設定
  database_name   = "production_db"
  master_username = "admin"
  master_password = var.db_password  # Secrets Managerから取得推奨
  
  # バックアップ設定
  backup_retention_period = 30
  preferred_backup_window = "03:00-04:00"
  
  # モニタリング
  enabled_cloudwatch_logs_exports = ["error", "general", "slowquery"]
  monitoring_interval = 60
}
```

#### Staging環境（コスト最適化構成）
```hcl
module "rds" {
  source = "../../modules/rds"

  environment = "staging"
  
  # クラスター設定
  cluster_identifier = "staging-aurora-cluster"
  engine_version     = "8.0.mysql_aurora.3.02.0"
  
  # インスタンス設定（単一インスタンス）
  instance_class = "db.t4g.small"
  instance_count = 1  # プライマリのみ
  
  # ネットワーク設定
  subnet_ids = ["subnet-xxx"]
  vpc_security_group_ids = ["sg-rds123"]
  
  # データベース設定
  database_name   = "staging_db"
  master_username = "admin"
  
  # バックアップ設定（短期保持）
  backup_retention_period = 7
  preferred_backup_window = "04:00-05:00"
  
  # モニタリング（基本のみ）
  monitoring_interval = 0  # 拡張モニタリング無効
}
```

## 入力変数

### 基本設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `environment` | string | - | 環境名（staging, production） |
| `cluster_identifier` | string | - | Auroraクラスター識別子 |
| `engine` | string | `aurora-mysql` | データベースエンジン |
| `engine_version` | string | `8.0.mysql_aurora.3.02.0` | エンジンバージョン |
| `engine_mode` | string | `provisioned` | エンジンモード |

### インスタンス設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `instance_class` | string | `db.t4g.small` | DBインスタンスクラス |
| `instance_count` | number | `1` | インスタンス数（1:プライマリのみ、2:レプリカ含む） |
| `availability_zones` | list(string) | `[]` | 配置するAZのリスト |
| `publicly_accessible` | bool | `false` | パブリックアクセス許可 |

### データベース設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `database_name` | string | - | 初期データベース名 |
| `master_username` | string | `admin` | マスターユーザー名 |
| `master_password` | string | - | マスターパスワード（Secrets Manager推奨） |
| `port` | number | `3306` | データベースポート |

### ネットワーク設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `subnet_ids` | list(string) | - | DBサブネットグループ用サブネットID |
| `vpc_security_group_ids` | list(string) | - | セキュリティグループIDリスト |

### バックアップ・メンテナンス
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `backup_retention_period` | number | `7` | バックアップ保持期間（日） |
| `preferred_backup_window` | string | `03:00-04:00` | 優先バックアップ時間（UTC） |
| `preferred_maintenance_window` | string | `sun:04:00-sun:05:00` | 優先メンテナンス時間（UTC） |
| `skip_final_snapshot` | bool | `false` | 削除時の最終スナップショット作成スキップ |

### モニタリング
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `enabled_cloudwatch_logs_exports` | list(string) | `[]` | CloudWatchログ出力タイプ |
| `monitoring_interval` | number | `0` | 拡張モニタリング間隔（秒） |
| `monitoring_role_arn` | string | - | 拡張モニタリング用IAMロールARN |

## 出力値

| 出力名 | 説明 |
|--------|------|
| `cluster_id` | Auroraクラスター識別子 |
| `cluster_arn` | AuroraクラスターARN |
| `cluster_endpoint` | クラスターエンドポイント（書き込み） |
| `cluster_reader_endpoint` | クラスターリーダーエンドポイント（読み取り） |
| `cluster_members` | クラスターメンバーインスタンスリスト |
| `database_name` | データベース名 |
| `master_username` | マスターユーザー名 |
| `port` | データベースポート |
| `primary_instance_id` | プライマリインスタンスID |
| `replica_instance_ids` | レプリカインスタンスIDリスト |

## セキュリティ機能

### 暗号化
- **保存時暗号化**: KMS による自動暗号化
- **転送時暗号化**: SSL/TLS接続サポート
- **バックアップ暗号化**: 自動バックアップも暗号化

### アクセス制御
```hcl
# セキュリティグループ設定例
resource "aws_security_group" "rds" {
  name   = "${var.environment}-rds-sg"
  vpc_id = var.vpc_id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [
      aws_security_group.ecs.id,
      aws_security_group.bastion.id
    ]
  }
}
```

### 認証情報管理
```hcl
# Secrets Manager連携
resource "aws_secretsmanager_secret" "db_password" {
  name = "${var.environment}-db-password"
}

resource "aws_secretsmanager_secret_version" "db_password" {
  secret_id     = aws_secretsmanager_secret.db_password.id
  secret_string = random_password.db.result
}
```

## パフォーマンス最適化

### インスタンスサイジング推奨
| ワークロード | vCPU | メモリ | インスタンスタイプ | 月額料金（東京） |
|-------------|------|--------|------------------|----------------|
| 開発/検証 | 2 | 1 GB | db.t4g.micro | 約2,000円 |
| 小規模本番 | 2 | 4 GB | db.t4g.small | 約4,000円 |
| 中規模本番 | 2 | 8 GB | db.t4g.medium | 約8,000円 |
| 大規模本番 | 4 | 16 GB | db.r6g.large | 約20,000円 |

### パラメータチューニング
```hcl
resource "aws_rds_cluster_parameter_group" "aurora" {
  family = "aurora-mysql8.0"

  # 接続数設定
  parameter {
    name  = "max_connections"
    value = "1000"
  }

  # クエリキャッシュ
  parameter {
    name  = "query_cache_type"
    value = "1"
  }

  # スロークエリログ
  parameter {
    name  = "slow_query_log"
    value = "1"
  }

  parameter {
    name  = "long_query_time"
    value = "2"
  }
}
```

## 監視・アラート

### CloudWatchメトリクス
```bash
# CPU使用率の確認
aws cloudwatch get-metric-statistics \
  --namespace AWS/RDS \
  --metric-name CPUUtilization \
  --dimensions Name=DBClusterIdentifier,Value=aurora-cluster \
  --start-time 2024-09-17T00:00:00Z \
  --end-time 2024-09-17T23:59:59Z \
  --period 300 \
  --statistics Average

# 接続数の確認
aws cloudwatch get-metric-statistics \
  --namespace AWS/RDS \
  --metric-name DatabaseConnections \
  --dimensions Name=DBClusterIdentifier,Value=aurora-cluster \
  --period 300 \
  --statistics Maximum
```

### スロークエリの分析
```sql
-- Performance Schemaでのクエリ分析
SELECT 
    digest_text,
    count_star,
    sum_timer_wait/1000000000000 as total_latency_sec,
    avg_timer_wait/1000000000000 as avg_latency_sec
FROM performance_schema.events_statements_summary_by_digest
ORDER BY sum_timer_wait DESC
LIMIT 10;
```

## バックアップ・リストア

### 自動バックアップ
- 毎日自動実行
- ポイントインタイムリカバリ対応（5分前まで復元可能）
- 保持期間: 7-35日（設定可能）

### 手動スナップショット
```bash
# スナップショット作成
aws rds create-db-cluster-snapshot \
  --db-cluster-snapshot-identifier manual-snapshot-$(date +%Y%m%d) \
  --db-cluster-identifier aurora-cluster

# スナップショットからリストア
aws rds restore-db-cluster-from-snapshot \
  --db-cluster-identifier restored-cluster \
  --snapshot-identifier manual-snapshot-20240917
```

## 料金見積もり

### Production環境（Multi-AZ、t4g.medium × 2）
| 項目 | 料金 |
|------|------|
| インスタンス料金 | 約16,000円/月 |
| ストレージ料金（100GB） | 約1,200円/月 |
| バックアップストレージ（200GB） | 約600円/月 |
| I/O料金 | 約2,000円/月 |
| **合計** | **約19,800円/月** |

### Staging環境（Single-AZ、t4g.small × 1）
| 項目 | 料金 |
|------|------|
| インスタンス料金 | 約4,000円/月 |
| ストレージ料金（50GB） | 約600円/月 |
| バックアップストレージ（100GB） | 約300円/月 |
| I/O料金 | 約500円/月 |
| **合計** | **約5,400円/月** |

## トラブルシューティング

### 接続エラー
1. セキュリティグループの設定確認
2. サブネットグループの設定確認
3. エンドポイントとポートの確認
4. 認証情報の確認

### パフォーマンス低下
1. CloudWatchメトリクス確認（CPU、メモリ、I/O）
2. スロークエリログの分析
3. インデックスの最適化
4. インスタンスサイズの見直し

### フェイルオーバー時の挙動
```bash
# クラスターの状態確認
aws rds describe-db-clusters \
  --db-cluster-identifier aurora-cluster

# フェイルオーバーの手動実行（テスト用）
aws rds failover-db-cluster \
  --db-cluster-identifier aurora-cluster \
  --target-db-instance-identifier replica-instance
```

## メンテナンス

### バージョンアップグレード
```bash
# マイナーバージョン自動アップグレード
aws rds modify-db-cluster \
  --db-cluster-identifier aurora-cluster \
  --auto-minor-version-upgrade \
  --apply-immediately

# メジャーバージョンアップグレード（計画的実施）
aws rds modify-db-cluster \
  --db-cluster-identifier aurora-cluster \
  --engine-version 8.0.mysql_aurora.3.03.0 \
  --apply-immediately
```

## ベストプラクティス

1. **高可用性設計**
   - Production環境では必ずMulti-AZ構成
   - 自動フェイルオーバーの有効化
   - 定期的なフェイルオーバーテスト

2. **セキュリティ**
   - Secrets Managerでの認証情報管理
   - SSL/TLS接続の強制
   - 最小権限の原則に基づくIAM設定

3. **コスト最適化**
   - 適切なインスタンスサイズの選択
   - 開発環境でのスケジュール停止
   - リザーブドインスタンスの活用（長期利用時）

## 関連リソース

- [Amazon Aurora Documentation](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/)
- [Aurora MySQL Reference](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraMySQLReleaseNotes/)
- [Aurora Pricing](https://aws.amazon.com/rds/aurora/pricing/)
- [Terraform AWS Provider - RDS](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/rds_cluster)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - Aurora MySQL 8.0対応 |