# VPC Module

このモジュールは、AWS Virtual Private Cloud (VPC) とネットワーク関連リソースを作成・管理するためのTerraformモジュールです。
アプリケーションの基盤となるネットワーク環境を提供し、セキュアな通信とコスト最適化を実現します。

## 機能

- VPCの作成または既存VPCの参照
- パブリック・プライベートサブネットの作成と管理
- インターネットゲートウェイの設定
- ルートテーブルの構成
- VPCエンドポイントによるAWSサービスへのプライベート接続
- NAT Instanceを利用したプライベートサブネットのインターネット接続

## アーキテクチャ

### ネットワーク構成
```
┌─────────────────────────────────────────────────────────────────┐
│                         VPC (10.0.0.0/16)                       │
│                                                                 │
│  ┌───────────────────────┐        ┌──────────────────────┐      │
│  │   Public Subnet A     │        │   Public Subnet C    │      │
│  │   10.0.0.0/24         │        │   10.0.1.0/24        │      │
│  │                       │        │                      │      │
│  │  ┌────────────┐       │        │  ┌────────────┐      │      │
│  │  │    NAT     │       │        │  │     ALB    │      │      │
│  │  │  Instance  │       │        │  │            │      │      │
│  │  └────────────┘       │        │  └────────────┘      │      │
│  └──────────┬────────────┘        └──────────────────────┘      │
│             │                                                   │
│             │ Route                                             │
│             ↓                                                   │
│  ┌───────────────────────┐        ┌──────────────────────┐      │
│  │  Private Subnet A     │        │  Private Subnet C    │      │
│  │   10.0.2.0/24         │        │   10.0.3.0/24        │      │
│  │                       │        │                      │      │
│  │  ┌────────────┐       │        │  ┌────────────┐      │      │
│  │  │    ECS     │       │        │  │    ECS     │      │      │
│  │  │   Tasks    │       │        │  │   Tasks    │      │      │
│  │  └────────────┘       │        │  └────────────┘      │      │
│  └───────────────────────┘        └──────────────────────┘      │
│                                                                 │
│  VPC Endpoints:                                                 │
│  ├─ S3 (Gateway Endpoint)                                       │
│  ├─ SSM, SSM Messages, CloudWatch Logs                          │
│  ├─ ECR API, ECR Docker                                         │
│  ├─ Secrets Manager                                             │
│  └─ SES, SQS                                                    │
└─────────────────────────────────────────────────────────────────┘
```

### VPCエンドポイント構成
```
┌─────────────────────────────────────────┐
│            VPC Endpoints                │
│                                         │
│  Gateway Endpoints:                     │
│  ┌─────────────────────────────────┐    │
│  │  S3 - データ転送コスト削減          │    │
│  └─────────────────────────────────┘    │
│                                         │
│  Interface Endpoints:                   │
│  ┌─────────────────────────────────┐    │
│  │  SSM - パラメータ管理              │    │
│  │  Secrets Manager - 秘密情報管理   │    │
│  │  CloudWatch Logs - ログ送信       │    │
│  │  ECR - コンテナイメージ取得         │    │
│  │  SES - メール送信                 │    │
│  │  SQS - キューアクセス              │    │
│  └─────────────────────────────────┘    │
└─────────────────────────────────────────┘
```

## 使用方法

### 基本的な使用例

#### 新規VPC作成パターン
```hcl
module "vpc" {
  source = "../../modules/vpc"

  environment = "staging"
  region      = "ap-northeast-1"
  
  # VPC設定
  vpc_cidr = "10.0.0.0/16"
  
  # パブリックサブネット設定
  public_subnet_ids = ["subnet-xxx", "subnet-yyy"]
  public_subnet_cidrs = ["10.0.0.0/24", "10.0.1.0/24"]
  public_subnet_azs = ["ap-northeast-1a", "ap-northeast-1c"]
  
  # プライベートサブネット設定
  private_subnet_cidrs = {
    "app-subnet-a" = {
      cidr = "10.0.2.0/24"
      az   = "ap-northeast-1a"
      name = "app-private-subnet-a"
    }
    "app-subnet-c" = {
      cidr = "10.0.3.0/24"
      az   = "ap-northeast-1c"
      name = "app-private-subnet-c"
    }
  }
  
  # NAT Instance設定
  nat_instance_network_interface_id = "eni-xxx"
  
  # セキュリティグループ
  ssm_security_group_id = "sg-xxx"
  secrets_security_group_id = "sg-yyy"
}
```

#### 既存VPC参照パターン
```hcl
module "vpc" {
  source = "../../modules/vpc"

  environment = "production"
  region      = "ap-northeast-1"
  
  # 既存VPC参照
  existing_vpc_id = "vpc-existing123"
  vpc_cidr = "10.0.0.0/16"
  
  # 既存サブネット参照
  existing_public_subnet_ids = ["subnet-pub1", "subnet-pub2"]
  existing_private_subnet_ids = ["subnet-priv1", "subnet-priv2"]
  
  # 既存リソース参照
  existing_igw_id = "igw-existing123"
  existing_public_route_table_id = "rtb-public123"
}
```

## 入力変数

| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `environment` | string | - | 環境名（staging, production） |
| `region` | string | - | AWSリージョン |
| `vpc_cidr` | string | - | VPCのCIDRブロック |
| `existing_vpc_id` | string | `""` | 既存VPC ID（既存VPC使用時） |
| `public_subnet_ids` | list(string) | `[]` | パブリックサブネットIDリスト |
| `public_subnet_cidrs` | list(string) | `[]` | パブリックサブネットCIDRリスト |
| `public_subnet_azs` | list(string) | `[]` | パブリックサブネットAZリスト |
| `public_subnet_names` | list(string) | `[]` | パブリックサブネット名リスト |
| `private_subnet_cidrs` | map(object) | `{}` | プライベートサブネット設定マップ |
| `existing_public_subnet_ids` | list(string) | `[]` | 既存パブリックサブネットIDリスト |
| `existing_private_subnet_ids` | list(string) | `[]` | 既存プライベートサブネットIDリスト |
| `existing_igw_id` | string | `""` | 既存インターネットゲートウェイID |
| `existing_public_route_table_id` | string | `""` | 既存パブリックルートテーブルID |
| `existing_private_route_table_id` | string | `""` | 既存プライベートルートテーブルID |
| `nat_instance_network_interface_id` | string | `""` | NAT InstanceのENI ID |
| `ssm_security_group_id` | string | - | SSM用セキュリティグループID |
| `secrets_security_group_id` | string | - | Secrets Manager用セキュリティグループID |
| `cloudwatch_security_group_id` | string | - | CloudWatch用セキュリティグループID |
| `ecr_security_group_id` | string | - | ECR用セキュリティグループID |
| `ses_security_group_id` | string | - | SES用セキュリティグループID |
| `sqs_security_group_id` | string | - | SQS用セキュリティグループID |

## 出力値

| 出力名 | 説明 |
|--------|------|
| `vpc_id` | VPC ID |
| `vpc_cidr_block` | VPC CIDRブロック |
| `public_subnet_ids` | パブリックサブネットIDリスト |
| `public_subnet_names` | パブリックサブネット名リスト |
| `public_subnet_cidrs` | パブリックサブネットCIDRリスト |
| `public_subnet_azs` | パブリックサブネットAZリスト |
| `private_subnet_ids` | プライベートサブネットIDリスト |
| `private_subnet_names` | プライベートサブネット名リスト |
| `private_subnet_cidrs` | プライベートサブネットCIDRリスト |
| `private_subnet_azs` | プライベートサブネットAZリスト |
| `igw_id` | インターネットゲートウェイID |
| `public_route_table_id` | パブリックルートテーブルID |
| `public_route_table_name` | パブリックルートテーブル名 |
| `private_route_table_ids` | プライベートルートテーブルIDリスト |
| `private_route_table_names` | プライベートルートテーブル名リスト |

## セキュリティ機能

### ネットワーク分離
- パブリック・プライベートサブネットの明確な分離
- プライベートサブネットはNAT Instance経由でインターネット接続
- セキュリティグループによる厳格なアクセス制御

### VPCエンドポイント
- AWSサービスへのプライベート接続によりインターネットを経由しない通信
- データ転送コストの削減
- セキュリティの向上（通信がAWSネットワーク内で完結）

## コスト最適化

### NAT Instance vs NAT Gateway
- **NAT Instance使用**: 月額約2,000円～（t3.nano使用時）
- **NAT Gateway使用時**: 月額約5,400円～ + データ処理料金
- **節約額**: 月額約3,000円以上

### VPCエンドポイントによるコスト削減
- **S3 Gateway Endpoint**: データ転送料金削減（インターネット経由: $0.114/GB → VPCエンドポイント: $0/GB）
- **Interface Endpoints**: 頻繁にアクセスするサービスのデータ転送コスト削減

### 環境別コスト比較
| リソース | Production | Staging | 月額差額 |
|----------|------------|---------|----------|
| NAT構成 | NAT Instance (t3.small) | NAT Instance (t3.nano) | 約1,500円 |
| VPCエンドポイント | 全サービス | 必要最小限 | 約2,000円 |
| 合計 | 約4,000円 | 約2,000円 | 約2,000円 |

## 監視・メンテナンス

### NAT Instance監視
```bash
# NAT Instanceのステータス確認
aws ec2 describe-instances --instance-ids <nat-instance-id>

# ネットワークインターフェース確認
aws ec2 describe-network-interfaces --network-interface-ids <eni-id>
```

### VPCエンドポイント監視
```bash
# VPCエンドポイントステータス確認
aws ec2 describe-vpc-endpoints --vpc-endpoint-ids <endpoint-id>

# エンドポイント接続確認
aws ec2 describe-vpc-endpoint-connections
```

## トラブルシューティング

### プライベートサブネットからインターネット接続できない
1. NAT Instanceのステータス確認
2. ルートテーブルの設定確認（0.0.0.0/0がNAT Instanceを指している）
3. セキュリティグループの設定確認
4. NAT Instanceのソース/デスティネーションチェック無効化確認

### VPCエンドポイント経由でサービスにアクセスできない
1. エンドポイントのステータス確認
2. セキュリティグループの設定確認
3. エンドポイントポリシーの確認
4. DNSホスト名解決の設定確認

### サブネット作成エラー
1. CIDR範囲の重複確認
2. AZの可用性確認
3. VPCのIPアドレス残量確認

## ベストプラクティス

1. **サブネット設計**
   - 将来の拡張を考慮したCIDR設計
   - 最低2つのAZにまたがる構成で高可用性を確保
   - パブリック・プライベートサブネットの明確な分離

2. **セキュリティ**
   - 最小権限の原則に基づくセキュリティグループ設定
   - VPCエンドポイントの活用によるインターネット露出の最小化
   - ネットワークACLによる追加のセキュリティレイヤー

3. **コスト管理**
   - NAT Instanceの適切なサイズ選定
   - 不要なVPCエンドポイントの削除
   - データ転送パターンの分析と最適化

## 関連リソース

- [AWS VPC Documentation](https://docs.aws.amazon.com/vpc/)
- [VPC Endpoints Documentation](https://docs.aws.amazon.com/vpc/latest/privatelink/)
- [NAT Instances Documentation](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_NAT_Instance.html)
- [Terraform AWS Provider - VPC](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - 基本VPC構成とVPCエンドポイント対応 |