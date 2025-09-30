# AWS SQS Module

このモジュールは、AWS Simple Queue Service (SQS)を使用して信頼性の高いメッセージキューシステムを構築するためのTerraformモジュールです。
t-hpサービス、t-sampleサービス、t-pocketサービスで使用される非同期処理、バッチ処理、マイクロサービス間通信を想定して設計されています。

## 機能

- 複数サービス対応のメッセージキュー
- デッドレターキューによる失敗メッセージ処理
- ロングポーリングによる効率的なメッセージ取得
- 可視性タイムアウトによる重複処理防止
- 環境別キュー管理（staging/production）
- 自動リトライ機構
- メッセージ保持期間の最適化

## アーキテクチャ

### SQS キューアーキテクチャ
```
┌───────────────────────────────────────────────────────────────┐
│                    SQS Queue Architecture                     │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                Main Application Queue                    │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │              Standard Queue                         │ │ │
│  │  │                                                     │ │ │
│  │  │ • app-queue                                         │ │ │
│  │  │ • Visibility Timeout: 60s                           │ │ │
│  │  │ • Message Retention: 4 days                         │ │ │
│  │  │ • Long Polling: 10s                                 │ │ │
│  │  │ • Max Receive Count: 5                              │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  │                                │                         │ │
│  │                                ▼ (Failed Messages)       │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │            Dead Letter Queue                        │ │ │
│  │  │                                                     │ │ │
│  │  │ • app-dead-letter-queue                             │ │ │
│  │  │ • Message Retention: 14 days                        │ │ │
│  │  │ • Manual Review Required                            │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                t-pocket Service Queue                    │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │              Standard Queue                         │ │ │
│  │  │                                                     │ │ │
│  │  │ • t-pocket-queue                                    │ │ │
│  │  │ • Visibility Timeout: 60s                           │ │ │
│  │  │ • Message Retention: 4 days                         │ │ │
│  │  │ • Long Polling: 10s                                 │ │ │
│  │  │ • Max Receive Count: 5                              │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  │                                │                         │ │
│  │                                ▼ (Failed Messages)       │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │            Dead Letter Queue                        │ │ │
│  │  │                                                     │ │ │
│  │  │ • t-pocket-dead-letter-queue                        │ │ │
│  │  │ • Message Retention: 14 days                        │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                t-hp Admin Service Queue                  │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │              Standard Queue                         │ │ │
│  │  │                                                     │ │ │
│  │  │ • t-hp-admin-queue                                  │ │ │
│  │  │ • Visibility Timeout: 60s                           │ │ │
│  │  │ • Message Retention: 4 days                         │ │ │
│  │  │ • Long Polling: 10s                                 │ │ │
│  │  │ • Max Receive Count: 5                              │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  │                                │                         │ │
│  │                                ▼ (Failed Messages)       │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │            Dead Letter Queue                        │ │ │
│  │  │                                                     │ │ │
│  │  │ • t-hp-admin-dead-letter-queue                      │ │ │
│  │  │ • Message Retention: 14 days                        │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
└───────────────────────────────────────────────────────────────┘
```

### メッセージ処理フロー
```
┌───────────────────────────────────────────────────────────────┐
│                   Message Processing Flow                     │
│  ┌─────────────────────────────────────────────────────────┐  │
│  │                 Message Producer                        │  │
│  │  ┌─────────────┐ ┌─────────────┐ ┌─────────────────┐    │  │
│  │  │   ECS App   │ │  Lambda     │ │   EventBridge   │    │  │
│  │  │             │ │             │ │                 │    │  │
│  │  │ • API calls │ │ • Scheduled │ │ • Event-driven  │    │  │
│  │  │ • User      │ │   jobs      │ │   processing    │    │  │
│  │  │   actions   │ │ • Batch     │ │                 │    │  │
│  │  │             │ │   process   │ │                 │    │  │
│  │  └─────────────┘ └─────────────┘ └─────────────────┘    │  │
│  └─────────────────────────────────────────────────────────┘  │
│                                │                              │
│                                ▼ Send Message                 │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                    SQS Queue                             │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │              Message Storage                        │ │ │
│  │  │                                                     │ │ │
│  │  │ • FIFO ordering (if FIFO queue)                     │ │ │
│  │  │ • Deduplication                                     │ │ │
│  │  │ • Visibility timeout                                │ │ │
│  │  │ • Long polling                                      │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                │                              │
│                                ▼ Receive Message              │
│  ┌─────────────────────────────────────────────────────────┐  │
│  │                Message Consumer                         │  │
│  │  ┌─────────────┐ ┌─────────────┐ ┌─────────────────┐    │  │
│  │  │   ECS       │ │  Lambda     │ │   EC2           │    │  │
│  │  │   Worker    │ │             │ │   Instance      │    │  │
│  │  │             │ │ • Trigger   │ │                 │    │  │
│  │  │ • Batch     │ │ • Auto      │ │ • Custom        │    │  │
│  │  │   process   │ │   scaling   │ │   worker        │    │  │
│  │  │ • Real-time │ │             │ │                 │    │  │
│  │  │   process   │ │             │ │                 │    │  │
│  │  └─────────────┘ └─────────────┘ └─────────────────┘    │  │
│  └─────────────────────────────────────────────────────────┘  │
│                    │                    │                     │
│                    ▼ Success            ▼ Failure             │
│  ┌─────────────────────┐    ┌─────────────────────────────┐   │
│  │   Message Delete    │    │       Dead Letter Queue     │   │
│  │                     │    │                             │   │
│  │ • Processing        │    │ • Max receive count         │   │
│  │   Complete          │    │   exceeded                  │   │
│  │ • Message removed   │    │ • Manual investigation      │   │
│  │   from queue        │    │ • Retry after fix           │   │
│  └─────────────────────┘    └─────────────────────────────┘   │
└───────────────────────────────────────────────────────────────┘
```

### ECSワーカーとの統合
```
┌───────────────────────────────────────────────────────────────┐
│                 ECS Worker Integration                        │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                  ECS Cluster                             │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │                ECS Service                          │ │ │
│  │  │  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐    │ │ │
│  │  │  │   Worker    │ │   Worker    │ │   Worker    │    │ │ │
│  │  │  │   Task 1    │ │   Task 2    │ │   Task N    │    │ │ │
│  │  │  │             │ │             │ │             │    │ │ │
│  │  │  │ • SQS Poll  │ │ • SQS Poll  │ │ • SQS Poll  │    │ │ │
│  │  │  │ • Process   │ │ • Process   │ │ • Process   │    │ │ │
│  │  │  │ • Delete    │ │ • Delete    │ │ • Delete    │    │ │ │
│  │  │  │   Message   │ │   Message   │ │   Message   │    │ │ │
│  │  │  └─────────────┘ └─────────────┘ └─────────────┘    │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                │                              │
│                                ▼ IAM Role                     │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                   IAM Permissions                        │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │              SQS Actions                            │ │ │
│  │  │                                                     │ │ │
│  │  │ • sqs:ReceiveMessage                                │ │ │
│  │  │ • sqs:DeleteMessage                                 │ │ │
│  │  │ • sqs:GetQueueAttributes                            │ │ │
│  │  │ • sqs:ChangeMessageVisibility                       │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
└───────────────────────────────────────────────────────────────┘
```

## 使用方法

### 基本的な使用例

#### Production環境
```hcl
module "sqs" {
  source = "../../modules/sqs"

  environment = "production"
  region      = "ap-northeast-1"
}
```

#### Staging環境
```hcl
module "sqs" {
  source = "../../modules/sqs"

  environment = "staging"
  region      = "ap-northeast-1"
}
```

### ECS ワーカータスクでの使用例

#### タスク定義
```json
{
  "family": "sqs-worker",
  "taskRoleArn": "arn:aws:iam::123456789012:role/ecs-sqs-worker-role",
  "networkMode": "awsvpc",
  "cpu": "256",
  "memory": "512",
  "containerDefinitions": [
    {
      "name": "worker",
      "image": "your-app:latest",
      "environment": [
        {
          "name": "SQS_QUEUE_URL",
          "value": "${module.sqs.sqs_queue_url}"
        },
        {
          "name": "SQS_DLQ_URL", 
          "value": "${module.sqs.sqs_dead_letter_queue_url}"
        },
        {
          "name": "AWS_REGION",
          "value": "ap-northeast-1"
        }
      ]
    }
  ]
}
```

#### Python ワーカー実装例
```python
import boto3
import json
import logging
from typing import Dict, Any

class SQSWorker:
    def __init__(self, queue_url: str, region: str = 'ap-northeast-1'):
        self.sqs = boto3.client('sqs', region_name=region)
        self.queue_url = queue_url
        self.logger = logging.getLogger(__name__)

    def poll_messages(self):
        """メッセージをポーリングして処理"""
        while True:
            try:
                response = self.sqs.receive_message(
                    QueueUrl=self.queue_url,
                    MaxNumberOfMessages=10,  # 最大10メッセージを一度に取得
                    WaitTimeSeconds=20,      # ロングポーリング
                    VisibilityTimeoutSeconds=60
                )
                
                messages = response.get('Messages', [])
                
                for message in messages:
                    self.process_message(message)
                    
            except Exception as e:
                self.logger.error(f"Error polling messages: {e}")

    def process_message(self, message: Dict[str, Any]):
        """個別メッセージの処理"""
        try:
            # メッセージ本体の取得
            body = json.loads(message['Body'])
            receipt_handle = message['ReceiptHandle']
            
            # ビジネスロジックの実行
            result = self.handle_business_logic(body)
            
            if result:
                # 処理成功 - メッセージを削除
                self.delete_message(receipt_handle)
                self.logger.info(f"Message processed successfully: {message['MessageId']}")
            else:
                # 処理失敗 - 可視性タイムアウト後に再試行
                self.logger.warning(f"Message processing failed: {message['MessageId']}")
                
        except Exception as e:
            self.logger.error(f"Error processing message: {e}")

    def handle_business_logic(self, body: Dict[str, Any]) -> bool:
        """実際のビジネスロジック処理"""
        # 実装例：画像処理、データ変換、外部API呼び出しなど
        task_type = body.get('task_type')
        
        if task_type == 'image_resize':
            return self.resize_image(body.get('image_url'))
        elif task_type == 'data_sync':
            return self.sync_data(body.get('data'))
        else:
            self.logger.warning(f"Unknown task type: {task_type}")
            return False

    def delete_message(self, receipt_handle: str):
        """処理完了後のメッセージ削除"""
        self.sqs.delete_message(
            QueueUrl=self.queue_url,
            ReceiptHandle=receipt_handle
        )

# 使用例
if __name__ == "__main__":
    worker = SQSWorker(
        queue_url=os.environ['SQS_QUEUE_URL'],
        region=os.environ['AWS_REGION']
    )
    worker.poll_messages()
```

### Lambda トリガーでの使用例

```python
import json
import boto3

def lambda_handler(event, context):
    """SQSメッセージをLambdaで処理"""
    
    # SQSイベントから複数メッセージを処理
    for record in event['Records']:
        # SQSメッセージの内容を取得
        message_body = json.loads(record['body'])
        message_id = record['messageId']
        
        try:
            # ビジネスロジックの実行
            result = process_business_logic(message_body)
            
            print(f"Successfully processed message {message_id}")
            
        except Exception as e:
            print(f"Failed to process message {message_id}: {str(e)}")
            # Lambda SQSトリガーでは自動的にDLQにメッセージが送られる
            raise e

def process_business_logic(message_body):
    """実際の処理ロジック"""
    # 処理の実装
    pass
```

### IAM ポリシー設定例

```hcl
# ECSタスクロール用のポリシー
data "aws_iam_policy_document" "sqs_worker_policy" {
  statement {
    effect = "Allow"
    actions = [
      "sqs:ReceiveMessage",
      "sqs:DeleteMessage",
      "sqs:GetQueueAttributes",
      "sqs:ChangeMessageVisibility"
    ]
    resources = [
      module.sqs.sqs_queue_arn,
      module.sqs.t_pocket_sqs_queue_arn,
      module.sqs.t_hp_admin_sqs_queue_arn
    ]
  }

  # CloudWatchログ出力用
  statement {
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = ["arn:aws:logs:*:*:*"]
  }
}

resource "aws_iam_policy" "sqs_worker_policy" {
  name   = "${var.environment}-sqs-worker-policy"
  policy = data.aws_iam_policy_document.sqs_worker_policy.json
}

resource "aws_iam_role_policy_attachment" "sqs_worker_policy_attachment" {
  role       = aws_iam_role.ecs_task_role.name
  policy_arn = aws_iam_policy.sqs_worker_policy.arn
}
```

## 入力変数

| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `environment` | string | - | 環境名（staging, production） |
| `region` | string | `"ap-northeast-1"` | AWSリージョン |

## 出力値

| 出力名 | 説明 |
|--------|------|
| `sqs_queue_url` | メインアプリケーションSQSキューURL |
| `sqs_dead_letter_queue_url` | メインアプリケーションデッドレターキューURL |
| `sqs_queue_name` | メインアプリケーションSQSキュー名 |
| `t_pocket_sqs_queue_url` | t-pocket SQSキューURL |
| `t_pocket_sqs_dead_letter_queue_url` | t-pocket デッドレターキューURL |
| `t_pocket_sqs_queue_name` | t-pocket SQSキュー名 |
| `t_hp_admin_sqs_queue_url` | t-hp 管理画面SQSキューURL |
| `t_hp_admin_sqs_dead_letter_queue_url` | t-hp 管理画面デッドレターキューURL |
| `t_hp_admin_sqs_queue_name` | t-hp 管理画面SQSキュー名 |
| `t_hp_admin_sqs_dead_letter_queue_name` | t-hp 管理画面デッドレターキュー名 |

## セキュリティ機能

### IAM権限制御
- **最小権限の原則**: 必要最小限のSQS権限のみ付与
- **キュー別アクセス制御**: サービス別の権限分離
- **VPC エンドポイント**: プライベート接続によるセキュリティ強化

### メッセージ暗号化
```hcl
# 保存時暗号化の追加設定例
resource "aws_sqs_queue" "encrypted_queue" {
  name                      = "${var.environment}-encrypted-queue"
  kms_master_key_id        = aws_kms_key.sqs_key.arn
  kms_data_key_reuse_period_seconds = 300

  # その他の設定...
}

resource "aws_kms_key" "sqs_key" {
  description = "KMS key for SQS encryption"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action = "kms:*"
        Resource = "*"
      }
    ]
  })
}
```

### VPC エンドポイント設定
```hcl
# SQS用VPCエンドポイント
resource "aws_vpc_endpoint" "sqs" {
  vpc_id              = var.vpc_id
  service_name        = "com.amazonaws.${var.region}.sqs"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = var.private_subnet_ids
  security_group_ids  = [aws_security_group.sqs_endpoint.id]
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = "*"
        Action = [
          "sqs:ReceiveMessage",
          "sqs:SendMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes"
        ]
        Resource = "*"
      }
    ]
  })
}
```

## パフォーマンス最適化

### ロングポーリング最適化
- **Wait Time**: 10-20秒のロングポーリング設定
- **バッチ処理**: 最大10メッセージの一括取得
- **効率的リソース使用**: CPUとネットワークの最適化

### 可視性タイムアウト調整
```python
# 処理時間に応じた可視性タイムアウトの動的調整
def extend_visibility_timeout(sqs_client, queue_url, receipt_handle, seconds):
    """長時間処理の場合の可視性タイムアウト延長"""
    sqs_client.change_message_visibility(
        QueueUrl=queue_url,
        ReceiptHandle=receipt_handle,
        VisibilityTimeout=seconds
    )

# 使用例
extend_visibility_timeout(sqs, queue_url, receipt_handle, 300)  # 5分延長
```

### スケーリング戦略
```hcl
# ECSサービスのオートスケーリング設定
resource "aws_appautoscaling_target" "sqs_worker" {
  max_capacity       = 10
  min_capacity       = 1
  resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.worker.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "sqs_worker_scale_up" {
  name               = "sqs-worker-scale-up"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.sqs_worker.resource_id
  scalable_dimension = aws_appautoscaling_target.sqs_worker.scalable_dimension
  service_namespace  = aws_appautoscaling_target.sqs_worker.service_namespace

  target_tracking_scaling_policy_configuration {
    target_value = 10  # キューの可視メッセージ数が10以下を維持

    customized_metric_specification {
      metric_name = "ApproximateNumberOfVisibleMessages"
      namespace   = "AWS/SQS"
      statistic   = "Average"
      
      dimensions = {
        QueueName = aws_sqs_queue.app_queue.name
      }
    }
  }
}
```

## 監視・アラート

### CloudWatchメトリクス

#### 重要メトリクス
- **ApproximateNumberOfVisibleMessages**: 処理待ちメッセージ数
- **ApproximateNumberOfMessagesNotVisible**: 処理中メッセージ数
- **NumberOfMessagesSent**: 送信メッセージ数
- **NumberOfMessagesReceived**: 受信メッセージ数
- **NumberOfMessagesDeleted**: 削除メッセージ数
- **ApproximateAgeOfOldestMessage**: 最古メッセージの経過時間

#### アラーム設定例
```hcl
# メッセージ滞留アラーム
resource "aws_cloudwatch_metric_alarm" "sqs_message_backlog" {
  alarm_name          = "${var.environment}-sqs-message-backlog"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "ApproximateNumberOfVisibleMessages"
  namespace           = "AWS/SQS"
  period              = "300"
  statistic           = "Average"
  threshold           = "100"  # 100メッセージ以上で警告
  alarm_description   = "SQS queue has too many messages"

  dimensions = {
    QueueName = aws_sqs_queue.app_queue.name
  }
}

# 最古メッセージ経過時間アラーム
resource "aws_cloudwatch_metric_alarm" "sqs_oldest_message" {
  alarm_name          = "${var.environment}-sqs-oldest-message"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "ApproximateAgeOfOldestMessage"
  namespace           = "AWS/SQS"
  period              = "300"
  statistic           = "Maximum"
  threshold           = "3600"  # 1時間以上で警告
  alarm_description   = "SQS queue has old unprocessed messages"

  dimensions = {
    QueueName = aws_sqs_queue.app_queue.name
  }
}

# デッドレターキューメッセージアラーム
resource "aws_cloudwatch_metric_alarm" "sqs_dlq_messages" {
  alarm_name          = "${var.environment}-sqs-dlq-messages"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "ApproximateNumberOfVisibleMessages"
  namespace           = "AWS/SQS"
  period              = "300"
  statistic           = "Average"
  threshold           = "0"  # 1件でもDLQにメッセージがあれば警告
  alarm_description   = "Messages found in dead letter queue"

  dimensions = {
    QueueName = aws_sqs_queue.app_dead_letter_queue.name
  }
}
```

### ダッシュボード設定例
```hcl
resource "aws_cloudwatch_dashboard" "sqs_dashboard" {
  dashboard_name = "${var.environment}-sqs-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        width  = 12
        height = 6
        properties = {
          metrics = [
            ["AWS/SQS", "ApproximateNumberOfVisibleMessages", "QueueName", aws_sqs_queue.app_queue.name],
            [".", "NumberOfMessagesSent", ".", "."],
            [".", "NumberOfMessagesReceived", ".", "."],
            [".", "NumberOfMessagesDeleted", ".", "."]
          ]
          period = 300
          stat   = "Sum"
          region = var.region
          title  = "SQS Queue Metrics"
        }
      }
    ]
  })
}
```

## コスト見積もり

### SQS料金体系

#### リクエスト料金
- **標準キュー**: $0.40/100万リクエスト
- **FIFOキュー**: $0.50/100万リクエスト（現在未使用）

#### データ転送料金
- **最初の1GB/月**: 無料
- **1GB超過分**: 通常のデータ転送料金

### 環境別コスト見積もり

#### Production環境（月間500万リクエスト）
- **SQSリクエスト**: $20/月
- **CloudWatch**: $5-10/月
- **データ転送**: $2-5/月
- **合計**: 約$27-35/月

#### Staging環境（月間100万リクエスト）
- **SQSリクエスト**: $4/月
- **CloudWatch**: $2-3/月
- **データ転送**: $1-2/月
- **合計**: 約$7-9/月

### コスト最適化のヒント
1. **バッチ処理**: 複数メッセージの一括取得
2. **ロングポーリング**: 不要なAPIコールの削減
3. **適切なTTL**: 不要なメッセージの早期削除
4. **監視の最適化**: 必要な指標のみ監視

## トラブルシューティング

### よくある問題と解決方法

#### 1. メッセージが重複して処理される
```bash
# 可視性タイムアウトの確認
aws sqs get-queue-attributes \
  --queue-url https://sqs.ap-northeast-1.amazonaws.com/123456789012/staging-app-queue \
  --attribute-names VisibilityTimeout

# 解決方法：可視性タイムアウトを処理時間より長く設定
```

#### 2. デッドレターキューにメッセージが蓄積
```bash
# DLQメッセージの確認
aws sqs receive-message \
  --queue-url https://sqs.ap-northeast-1.amazonaws.com/123456789012/staging-app-dead-letter-queue \
  --max-number-of-messages 10

# DLQメッセージの再処理
aws sqs send-message \
  --queue-url https://sqs.ap-northeast-1.amazonaws.com/123456789012/staging-app-queue \
  --message-body "$(aws sqs receive-message --queue-url DLQ_URL | jq -r '.Messages[0].Body')"
```

#### 3. ワーカーがメッセージを処理しない
```bash
# IAM権限の確認
aws sts assume-role --role-arn arn:aws:iam::123456789012:role/ecs-task-role --role-session-name test

# ECSタスクのログ確認
aws logs get-log-events \
  --log-group-name /ecs/sqs-worker \
  --log-stream-name ecs/worker/task-id
```

#### 4. パフォーマンス問題
```python
# メッセージ処理の最適化例
class OptimizedSQSWorker:
    def __init__(self, queue_url):
        self.queue_url = queue_url
        self.sqs = boto3.client('sqs')
    
    def process_messages_batch(self):
        """バッチ処理による効率化"""
        response = self.sqs.receive_message(
            QueueUrl=self.queue_url,
            MaxNumberOfMessages=10,  # 最大10件を一度に処理
            WaitTimeSeconds=20,      # ロングポーリング
            MessageAttributeNames=['All']
        )
        
        messages = response.get('Messages', [])
        if not messages:
            return
            
        # 並列処理
        from concurrent.futures import ThreadPoolExecutor
        with ThreadPoolExecutor(max_workers=5) as executor:
            futures = [executor.submit(self.process_single_message, msg) 
                      for msg in messages]
            
            for future in futures:
                future.result()  # 結果を待機
```

### デバッグコマンド集

```bash
# キューの状態確認
aws sqs get-queue-attributes \
  --queue-url $QUEUE_URL \
  --attribute-names All

# メッセージ数の確認
aws sqs get-queue-attributes \
  --queue-url $QUEUE_URL \
  --attribute-names ApproximateNumberOfMessages,ApproximateNumberOfMessagesNotVisible

# メッセージの中身確認（削除せずに確認）
aws sqs receive-message \
  --queue-url $QUEUE_URL \
  --max-number-of-messages 1 \
  --visibility-timeout-seconds 1

# キューの統計情報
aws cloudwatch get-metric-statistics \
  --namespace AWS/SQS \
  --metric-name ApproximateNumberOfVisibleMessages \
  --dimensions Name=QueueName,Value=staging-app-queue \
  --start-time 2024-09-16T00:00:00Z \
  --end-time 2024-09-17T00:00:00Z \
  --period 3600 \
  --statistics Average,Maximum
```

## ベストプラクティス

### メッセージ設計
1. **メッセージサイズ**: 256KB以下に制限
2. **JSON形式**: 構造化されたメッセージ形式
3. **冪等性**: 重複処理に対する考慮
4. **バージョニング**: メッセージ形式の変更管理

### エラーハンドリング
1. **リトライ戦略**: 指数バックオフの実装
2. **DLQ監視**: 失敗メッセージの定期的な確認
3. **ログ記録**: 詳細なエラーログの出力
4. **アラート設定**: 異常な状況の早期発見

### パフォーマンス
1. **バッチ処理**: 効率的なメッセージ処理
2. **並列処理**: 適切な同時実行数
3. **リソース管理**: メモリとCPUの最適化
4. **スケーリング**: 負荷に応じた自動スケール

### セキュリティ
1. **IAM権限**: 最小権限の原則
2. **VPCエンドポイント**: プライベート通信
3. **暗号化**: 機密データの保護
4. **監査**: アクセス履歴の記録

## 関連リソース

### AWS Documentation
- [Amazon SQS Developer Guide](https://docs.aws.amazon.com/sqs/)
- [SQS Best Practices](https://docs.aws.amazon.com/sqs/latest/dg/sqs-best-practices.html)
- [SQS Dead Letter Queues](https://docs.aws.amazon.com/sqs/latest/dg/sqs-dead-letter-queues.html)

### Terraform Documentation
- [AWS Provider - SQS Queue](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sqs_queue)
- [AWS Provider - SQS Queue Policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sqs_queue_policy)

### 実装パターン
- [Producer-Consumer Pattern](https://docs.aws.amazon.com/sqs/latest/dg/sqs-basic-architecture.html)
- [Fan-out Pattern](https://docs.aws.amazon.com/sqs/latest/dg/sqs-message-processing-patterns.html)
- [Circuit Breaker Pattern](https://microservices.io/patterns/reliability/circuit-breaker.html)

### 監視・運用ツール
- [AWS SQS CloudWatch Metrics](https://docs.aws.amazon.com/sqs/latest/dg/sqs-monitoring-using-cloudwatch.html)
- [AWS X-Ray with SQS](https://docs.aws.amazon.com/xray/latest/devguide/xray-services-sqs.html)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - マルチサービス非同期処理基盤対応 |