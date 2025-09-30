# Security Group Module

このモジュールは、AWS Security Group を作成・管理するためのTerraformモジュールです。
各サービス（ALB、ECS、RDS、ElastiCache、VPCエンドポイント等）に対する適切なネットワークアクセス制御を提供し、セキュアなインフラストラクチャを構築します。

## 機能

- 各サービス用セキュリティグループの作成
- インバウンド/アウトバウンドルールの管理
- セキュリティグループ間の依存関係管理
- VPCエンドポイント用セキュリティグループ
- 最小権限の原則に基づくアクセス制御
- 環境別のルール設定

## アーキテクチャ

### セキュリティグループ構成
```
┌──────────────────────────────────────────────────────────────┐
│                   Security Groups Architecture               │
│                                                              │
│  Internet                                                    │
│     │                                                        │
│     ▼                                                        │
│  ┌──────────────────────────────────────────────────────┐    │
│  │              ALB Security Group                      │    │
│  │  Inbound:  80 (HTTP)  ← 0.0.0.0/0                    │    │
│  │           443 (HTTPS) ← 0.0.0.0/0                    │    │
│  │  Outbound: All → Any                                 │    │
│  └────────────────────┬─────────────────────────────────┘    │
│                       │                                      │
│                       ▼                                      │
│  ┌──────────────────────────────────────────────────────┐    │
│  │            ECS Tasks Security Groups                 │    │
│  │  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐     │    │
│  │  │  Main App   │ │  T-Pocket   │ │    T-HP     │     │    │
│  │  │     SG      │ │     SG      │ │     SG      │     │    │
│  │  └─────────────┘ └─────────────┘ └─────────────┘     │    │
│  │  Inbound:  80 ← ALB SG                               │    │
│  │  Outbound: 443 → Internet (HTTPS APIs)               │    │
│  │           3306 → RDS SG                              │    │
│  │           6379 → ElastiCache SG                      │    │
│  └──────────────────────────────────────────────────────┘    │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐    │
│  │           Data Layer Security Groups                 │    │
│  │                                                      │    │
│  │  ┌──────────────────┐  ┌───────────────────┐         │    │
│  │  │     RDS SG       │  │  ElastiCache SG   │         │    │
│  │  │  Inbound: 3306   │  │  Inbound: 6379    │         │    │
│  │  │  ← ECS SGs       │  │  ← ECS SGs        │         │    │
│  │  └──────────────────┘  └───────────────────┘         │    │
│  └──────────────────────────────────────────────────────┘    │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐    │
│  │        VPC Endpoint Security Groups                  │    │
│  │                                                      │    │
│  │  ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐         │    │
│  │  │  SSM   │ │Secrets │ │  ECR   │ │  S3    │         │    │
│  │  │   SG   │ │   SG   │ │   SG   │ │   SG   │         │    │
│  │  └────────┘ └────────┘ └────────┘ └────────┘         │    │
│  │  Inbound: 443 ← Private Subnets CIDR                 │    │
│  └──────────────────────────────────────────────────────┘    │
└──────────────────────────────────────────────────────────────┘
```

### トラフィックフロー
```
┌───────────────────────────────────────────────────────────────┐
│                     Traffic Flow Diagram                      │
│                                                               │
│  1. Internet → ALB (Port 80/443)                              │
│     Rule: Allow from 0.0.0.0/0                                │
│                                                               │
│  2. ALB → ECS Tasks (Port 80)                                 │
│     Rule: Allow from ALB Security Group                       │
│                                                               │
│  3. ECS Tasks → RDS (Port 3306)                               │
│     Rule: Allow from ECS Security Groups                      │
│                                                               │
│  4. ECS Tasks → ElastiCache (Port 6379)                       │
│     Rule: Allow from ECS Security Groups                      │
│                                                               │
│  5. ECS Tasks → VPC Endpoints (Port 443)                      │
│     Rule: Allow from Private Subnet CIDR                      │
│                                                               │
│  6. NAT Instance → Internet (All Ports)                       │
│     Rule: Allow all outbound traffic                          │
└───────────────────────────────────────────────────────────────┘
```

## 使用方法

### 基本的な使用例

#### Production環境（厳格なルール設定）
```hcl
module "sg" {
  source = "../../modules/sg"

  environment = "production"
  vpc_id      = "vpc-xxx"
  
  # CIDR設定
  vpc_cidr_block = "10.0.0.0/16"
  private_subnet_cidrs = ["10.0.2.0/24", "10.0.3.0/24"]
  
  # ALBセキュリティグループ
  alb_ingress_rules = [
    {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
      description = "HTTP from Internet"
    },
    {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
      description = "HTTPS from Internet"
    }
  ]
  
  # ECSセキュリティグループ
  ecs_allowed_ports = {
    http = {
      port        = 80
      source_sg   = "alb"
      description = "HTTP from ALB"
    }
  }
  
  # RDSセキュリティグループ
  rds_allowed_security_groups = [
    "ecs-app",
    "ecs-batch",
    "bastion"
  ]
  
  # ElastiCacheセキュリティグループ
  redis_allowed_security_groups = [
    "ecs-app",
    "ecs-t-hp-front",
    "ecs-t-hp-admin"
  ]
}
```

#### Staging環境（開発用の緩和されたルール）
```hcl
module "sg" {
  source = "../../modules/sg"

  environment = "staging"
  vpc_id      = "vpc-xxx"
  
  # 開発者アクセス許可
  developer_ip_addresses = [
    "203.0.113.0/32",  # 開発者A
    "203.0.113.1/32"   # 開発者B
  ]
  
  # Bastion/踏み台サーバー用
  create_bastion_sg = true
  bastion_ssh_cidr_blocks = var.developer_ip_addresses
  
  # デバッグ用ポート開放
  enable_debug_ports = true
}
```

## 入力変数

### 基本設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `environment` | string | - | 環境名（staging, production） |
| `vpc_id` | string | - | VPC ID |
| `vpc_cidr_block` | string | - | VPC CIDRブロック |
| `private_subnet_cidrs` | list(string) | `[]` | プライベートサブネットCIDRリスト |

### ALBセキュリティグループ
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `create_alb_sg` | bool | `true` | ALBセキュリティグループ作成フラグ |
| `alb_sg_name` | string | `${environment}-alb-sg` | ALBセキュリティグループ名 |
| `alb_ingress_http_cidr` | list(string) | `["0.0.0.0/0"]` | HTTP許可CIDR |
| `alb_ingress_https_cidr` | list(string) | `["0.0.0.0/0"]` | HTTPS許可CIDR |

### ECSセキュリティグループ
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `create_ecs_sg` | bool | `true` | ECSセキュリティグループ作成フラグ |
| `ecs_app_sg_name` | string | `${environment}-ecs-app-sg` | メインアプリ用SG名 |
| `ecs_batch_sg_name` | string | `${environment}-ecs-batch-sg` | バッチ用SG名 |
| `ecs_allowed_alb_sg_id` | string | - | 許可するALBセキュリティグループID |

### RDSセキュリティグループ
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `create_rds_sg` | bool | `true` | RDSセキュリティグループ作成フラグ |
| `rds_sg_name` | string | `${environment}-rds-sg` | RDSセキュリティグループ名 |
| `rds_port` | number | `3306` | データベースポート |
| `rds_allowed_security_groups` | list(string) | `[]` | アクセス許可セキュリティグループIDリスト |

### ElastiCacheセキュリティグループ
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `create_redis_sg` | bool | `true` | Redisセキュリティグループ作成フラグ |
| `redis_sg_name` | string | `${environment}-redis-sg` | Redisセキュリティグループ名 |
| `redis_port` | number | `6379` | Redisポート |
| `redis_allowed_security_groups` | list(string) | `[]` | アクセス許可セキュリティグループIDリスト |

### VPCエンドポイント用セキュリティグループ
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `create_vpce_sg` | bool | `true` | VPCエンドポイントSG作成フラグ |
| `vpce_allowed_cidrs` | list(string) | - | VPCエンドポイントアクセス許可CIDR |

## 出力値

| 出力名 | 説明 |
|--------|------|
| `alb_security_group_id` | ALBセキュリティグループID |
| `ecs_app_security_group_id` | ECSメインアプリセキュリティグループID |
| `ecs_batch_security_group_id` | ECSバッチセキュリティグループID |
| `ecs_t_pocket_security_group_id` | T-PocketセキュリティグループID |
| `t_hp_admin_security_group_id` | T-HP AdminセキュリティグループID |
| `t_hp_front_security_group_id` | T-HP FrontセキュリティグループID |
| `rds_security_group_id` | RDSセキュリティグループID |
| `redis_security_group_id` | ElastiCacheセキュリティグループID |
| `ssm_security_group_id` | SSM VPCエンドポイントセキュリティグループID |
| `secrets_security_group_id` | Secrets Manager VPCエンドポイントセキュリティグループID |

## セキュリティ機能

### 最小権限の原則
```hcl
# 必要最小限のポートのみ開放
resource "aws_security_group_rule" "ecs_to_rds" {
  type                     = "ingress"
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.ecs_app.id
  security_group_id        = aws_security_group.rds.id
  description              = "MySQL access from ECS App only"
}
```

### 環境変数による制御
```hcl
# Production環境では特定IPのみ許可
variable "allowed_admin_ips" {
  default = {
    production = ["203.0.113.0/28"]  # 会社のIP範囲
    staging    = ["0.0.0.0/0"]       # 開発環境は制限なし
  }
}
```

### セキュリティグループチェーン
```hcl
# ALB → ECS → RDS/ElastiCache の階層的アクセス制御
locals {
  security_group_chain = {
    alb = {
      ingress_from = "internet"
      egress_to    = ["ecs"]
    }
    ecs = {
      ingress_from = ["alb"]
      egress_to    = ["rds", "elasticache", "vpce"]
    }
    rds = {
      ingress_from = ["ecs", "bastion"]
      egress_to    = []
    }
  }
}
```

## 監視・コンプライアンス

### AWS Config Rules
```hcl
# セキュリティグループの監査
resource "aws_config_config_rule" "sg_ssh_restricted" {
  name = "sg-ssh-restricted"
  
  source {
    owner             = "AWS"
    source_identifier = "INCOMING_SSH_DISABLED"
  }
  
  scope {
    compliance_resource_types = ["AWS::EC2::SecurityGroup"]
  }
}
```

### CloudWatch Logs Insights
```sql
-- 異常なセキュリティグループ変更の検知
fields @timestamp, userIdentity.principalId, requestParameters
| filter eventName = "AuthorizeSecurityGroupIngress"
| stats count() by userIdentity.principalId
```

### セキュリティグループ変更通知
```hcl
# EventBridge + SNS による変更通知
resource "aws_cloudwatch_event_rule" "sg_changes" {
  name        = "security-group-changes"
  description = "Capture all security group changes"
  
  event_pattern = jsonencode({
    source      = ["aws.ec2"]
    detail-type = ["AWS API Call via CloudTrail"]
    detail = {
      eventName = [
        "AuthorizeSecurityGroupIngress",
        "RevokeSecurityGroupIngress",
        "AuthorizeSecurityGroupEgress",
        "RevokeSecurityGroupEgress"
      ]
    }
  })
}
```

## トラブルシューティング

### 接続できない問題
1. セキュリティグループのインバウンドルール確認
```bash
aws ec2 describe-security-groups \
  --group-ids sg-xxx \
  --query 'SecurityGroups[0].IpPermissions'
```

2. ネットワークACLの確認
```bash
aws ec2 describe-network-acls \
  --filters "Name=association.subnet-id,Values=subnet-xxx"
```

3. ルートテーブルの確認
```bash
aws ec2 describe-route-tables \
  --filters "Name=association.subnet-id,Values=subnet-xxx"
```

### 循環参照エラー
```hcl
# 問題: 相互参照による循環参照
# 解決策: セキュリティグループルールを別リソースで定義

resource "aws_security_group" "app" {
  name = "app-sg"
  # ルールは定義しない
}

resource "aws_security_group" "db" {
  name = "db-sg"
  # ルールは定義しない
}

# 別リソースでルール定義
resource "aws_security_group_rule" "app_to_db" {
  type                     = "ingress"
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.app.id
  security_group_id        = aws_security_group.db.id
}
```

## ベストプラクティス

### 1. 命名規則
```hcl
# 環境-サービス-タイプ-sg の形式
locals {
  sg_naming = {
    alb   = "${var.environment}-alb-public-sg"
    ecs   = "${var.environment}-ecs-private-sg"
    rds   = "${var.environment}-rds-data-sg"
    redis = "${var.environment}-redis-cache-sg"
  }
}
```

### 2. タグ付け戦略
```hcl
# 一貫したタグ付け
locals {
  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "NetworkSecurity"
    CostCenter  = var.cost_center
  }
}
```

### 3. ルールの文書化
```hcl
# 各ルールに明確な説明を追加
resource "aws_security_group_rule" "example" {
  description = "Allow HTTPS from CloudFront IP ranges for API access"
  # ルールの目的、許可理由、レビュー日を記載
}
```

## セキュリティ監査

### 定期的な見直しチェックリスト
- [ ] 不要なポートが開いていないか
- [ ] 0.0.0.0/0 からのアクセスは必要最小限か
- [ ] 使用されていないセキュリティグループはないか
- [ ] ルールの説明は最新か
- [ ] アウトバウンドルールは適切か

### 自動化スクリプト
```bash
#!/bin/bash
# 未使用のセキュリティグループを検出

aws ec2 describe-security-groups \
  --query 'SecurityGroups[?length(GroupId[?starts_with(@, `eni-`)]) == `0`].[GroupId, GroupName]' \
  --output table
```

## 料金

セキュリティグループ自体は無料ですが、以下の関連コストに注意：

| 項目 | 説明 | コスト |
|------|------|--------|
| セキュリティグループ | ルール作成・管理 | 無料 |
| VPC Flow Logs | トラフィック分析用（オプション） | $0.50/GB |
| AWS Config | コンプライアンス監視（オプション） | $0.003/ルール評価 |
| CloudTrail | API呼び出し記録 | 最初の1つは無料 |

## 関連リソース

- [AWS Security Groups Documentation](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_SecurityGroups.html)
- [Security Group Rules Reference](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/security-group-rules-reference.html)
- [VPC Security Best Practices](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-security-best-practices.html)
- [Terraform AWS Provider - Security Group](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - マルチサービス対応セキュリティグループ |