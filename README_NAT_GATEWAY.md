# NATゲートウェイとNATインスタンスの切り替え設定

## 概要
このインフラストラクチャでは、NATゲートウェイとNATインスタンスを環境別に切り替えることができます。

## 設定方法

### 検証環境（staging）
検証環境ではデフォルトでNATインスタンスを使用します。

```hcl
# enviroments/staging/terraform.tfvars (Terraform Cloudで設定)
use_nat_gateway = false
nat_gateway_eip_id = ""  # NATインスタンス使用時は空文字
```

### 本番環境（production）
本番環境ではデフォルトでNATゲートウェイを使用します。

```hcl
# enviroments/production/terraform.tfvars (Terraform Cloudで設定)
use_nat_gateway = true
nat_gateway_eip_id = "eipalloc-xxxxxxxxx"  # var.nlb_eip_az_c_idの値を設定
```

## EIP IDの取得方法

AWSコンソールまたはCLIでElastic IP IDを取得してください：

```bash
aws ec2 describe-addresses --region ap-northeast-1
```

## 切り替え手順

### NATインスタンス → NATゲートウェイ
1. `use_nat_gateway = true` に設定
2. `nat_gateway_eip_id` に適切なEIP IDを設定
3. `terraform plan` で変更内容を確認
4. `terraform apply` で適用

### NATゲートウェイ → NATインスタンス
1. `use_nat_gateway = false` に設定
2. `nat_gateway_eip_id = ""` に設定（または削除）
3. `terraform plan` で変更内容を確認
4. `terraform apply` で適用

## 注意事項
- 切り替え時は一時的にインターネット接続が中断される可能性があります
- 本番環境での切り替えは慎重に行ってください
- EIP IDは環境に応じて適切なものを設定してください
