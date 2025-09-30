# AWS EC2 Module

このモジュールは、AWS EC2を使用してNATインスタンス機能を提供するためのTerraformモジュールです。
t-hpサービスで使用されるコスト効率的なNATソリューションを想定して設計されています。

## 機能

- NATインスタンス作成・管理
- Elastic IP設定
- キーペア管理
- 自動起動スクリプト設定
- コスト最適化（NAT Gatewayの代替）

## アーキテクチャ

### NAT インスタンス構成
```
┌───────────────────────────────────────────────┐
│              Public Subnet                    │
│  ┌──────────────────────────────────────────┐ │
│  │           NAT Instance                   │ │
│  │  ┌─────────────────────────────────────┐ │ │
│  │  │        EC2 Instance                 │ │ │
│  │  │ • Type: t4g.micro                   │ │ │
│  │  │ • AMI: NAT Instance AMI             │ │ │
│  │  │ • Source Dest Check: Disabled       │ │ │
│  │  └─────────────────────────────────────┘ │ │
│  │  ┌─────────────────────────────────────┐ │ │
│  │  │        Elastic IP                   │ │ │
│  │  │ • Static Public IP                  │ │ │
│  │  │ • Internet Gateway Access           │ │ │
│  │  └─────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────┘ │
└───────────────────────────────────────────────┘
                       │
                       ▼ Route Traffic
┌──────────────────────────────────────────────┐
│              Private Subnet                  │
│  ┌─────────────────────────────────────────┐ │
│  │          ECS Services                   │ │
│  │ • Outbound Internet Access              │ │
│  │ • Via NAT Instance                      │ │
│  └─────────────────────────────────────────┘ │
└──────────────────────────────────────────────┘
```

## 使用方法

### 基本的な使用例

```hcl
module "ec2" {
  source = "../../modules/ec2"

  environment = "staging"
  
  # ネットワーク設定
  public_subnet_id = module.vpc.public_subnet_az_a_id
  nat_instance_sg_id = module.sg.nat_instance_sg_id
  
  # EIP設定
  nlb_eip_az_a_id = module.vpc.eip_nat_az_a_allocation_id
  nlb_eip_az_c_id = module.vpc.eip_nat_az_c_allocation_id
  
  # SSH キー
  public_key = var.ssh_public_key
}
```

## セキュリティ機能

### ネットワークセキュリティ
- **セキュリティグループ**: ポート制限・ソース制限
- **SSH キーペア**: 安全なインスタンスアクセス
- **VPC内配置**: プライベートネットワーク保護

### アクセス制御
- **IAMロール**: EC2インスタンス用の最小権限
- **ソース・デスティネーションチェック無効**: NAT機能有効化

## パフォーマンス・コスト

### コスト最適化
- **t4g.micro インスタンス**: 低コスト ARM ベースインスタンス
- **NAT Gateway代替**: 月額 約$32 → 約$6-8 の削減
- **Elastic IP**: 固定IPアドレス

### 可用性考慮
- **シングルインスタンス**: コスト重視設計
- **自動復旧**: CloudWatch + Auto Scaling（オプション）

## トラブルシューティング

### 接続確認
```bash
# NAT機能確認
sudo iptables -t nat -L

# ルーティング確認
ip route show

# インターネット接続確認
curl -I https://www.google.com
```

## ベストプラクティス

### 運用
1. **監視**: CloudWatch メトリクス設定
2. **バックアップ**: 定期的なAMI作成
3. **セキュリティ更新**: 自動パッチ適用
4. **ログ管理**: VPC フローログ有効化

## 関連リソース

- [NAT Instances](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_NAT_Instance.html)
- [EC2 Instance Types](https://aws.amazon.com/ec2/instance-types/)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - NAT インスタンス対応 |