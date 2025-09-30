# ECSタスク配置制御の実装ガイド

## 概要
外部API連携でIP固定化が必要な場合のECSタスク配置制御方法

## 推奨実装：サブネット指定による制御

### 1. ECSモジュールに変数追加

```hcl
# modules/ecs/variables.tf
variable "force_single_az_batch" {
  description = "バッチタスクを単一AZに強制配置するかどうか"
  type        = bool
  default     = false
}

variable "batch_preferred_az_index" {
  description = "バッチタスクの優先AZインデックス（0=AZ-A, 1=AZ-C）"
  type        = number
  default     = 0
}
```

### 2. バッチサービス設定修正

```hcl
# modules/ecs/main.tf のバッチサービス部分
resource "aws_ecs_service" "batch_service" {
  name = "${var.environment}-${var.ecs_service_name__batch}"
  cluster = aws_ecs_cluster.cluster.arn
  task_definition = data.aws_ecs_task_definition.batch_task.arn
  desired_count = var.ecs_service_desired_count__batch
  launch_type = var.ecs_service_launch_type
  enable_execute_command = true

  network_configuration {
    # 条件分岐でサブネット選択
    subnets = var.force_single_az_batch ? 
              [var.private_subnet_ids[var.batch_preferred_az_index]] : 
              var.private_subnet_ids
    security_groups  = [var.service_security_group__batch]
    assign_public_ip = true
  }
  
  # 既存の設定は維持...
}
```

### 3. 環境別設定

#### 検証環境（staging）
```hcl
# enviroments/staging/main.tf
module "ecs" {
  # 既存設定...
  force_single_az_batch = true   # 単一AZ固定
  batch_preferred_az_index = 0   # AZ-A（NATインスタンスと同じAZ）
}
```

#### 本番環境（production）
```hcl
# enviroments/production/main.tf  
module "ecs" {
  # 既存設定...
  force_single_az_batch = true   # 単一AZ固定
  batch_preferred_az_index = 0   # AZ-A（NATゲートウェイと同じAZ）
}
```

### 4. 変数定義追加

```hcl
# enviroments/staging/variable.tf & enviroments/production/variable.tf
variable "force_single_az_batch" {
  description = "バッチタスクを単一AZに強制配置するかどうか"
  type        = bool
  default     = true  # デフォルトで固定
}

variable "batch_preferred_az_index" {
  description = "バッチタスクの優先AZインデックス"
  type        = number
  default     = 0  # AZ-A
}
```

## メリット・デメリット

### メリット
- **IP固定化**: 外部APIへのアクセスIPが固定される
- **コスト最適化**: クロスAZ通信料金が不要
- **シンプル**: 実装が簡単で理解しやすい

### デメリット
- **可用性低下**: 単一AZ障害でバッチ処理が停止
- **リソース制約**: 単一AZのリソースに依存

## 運用上の考慮事項

### 障害対応
- AZ障害時は手動で別AZに切り替え可能
- `batch_preferred_az_index` を変更してterraform apply

### モニタリング
- バッチタスクの配置AZを監視
- 外部API通信の送信元IPを定期確認

## 代替案

### 高可用性重視の場合
1. 両AZにNAT機能を配置
2. 外部業者に両方のIPを登録依頼
3. ECSタスクは両AZに分散配置継続

### コスト重視の場合
1. 現在の単一NAT + ECS配置制御（推奨実装）

