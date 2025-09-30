# CloudWatch Module

このモジュールは、AWS CloudWatch のログ・メトリクス・アラームを作成・管理するためのTerraformモジュールです。
アプリケーションとインフラストラクチャの包括的な監視を提供し、運用効率と可観測性を向上させます。

## 機能

- CloudWatchログループの作成・管理
- カスタムメトリクスとアラームの設定
- ログ保持期間の管理
- ダッシュボードの作成
- イベントルールによる自動化
- SNS通知との連携
- コストアラートの設定

## アーキテクチャ

### CloudWatch監視構成
```
┌──────────────────────────────────────────────────────────────────┐
│                      CloudWatch Architecture                     │
│                                                                  │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │                     Log Groups                              │ │
│  │                                                             │ │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │ │
│  │  │ ECS App Logs │  │ ALB Access   │  │ Lambda Logs  │       │ │
│  │  │              │  │     Logs     │  │              │       │ │
│  │  │ • PHP Error  │  │ • Request    │  │ • Function   │       │ │
│  │  │ • Nginx      │  │   Details    │  │   Execution  │       │ │
│  │  │   Access     │  │ • Response   │  │ • Error      │       │ │
│  │  │ • App Debug  │  │   Times      │  │   Logs       │       │ │
│  │  │              │  │              │  │              │       │ │
│  │  │ Retention:   │  │ Retention:   │  │ Retention:   │       │ │
│  │  │ 30 days      │  │ 14 days      │  │ 7 days       │       │ │
│  │  └──────────────┘  └──────────────┘  └──────────────┘       │ │
│  └─────────────────────────────────────────────────────────────┘ │
│                                                                  │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │                     Custom Metrics                          │ │
│  │                                                             │ │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │ │
│  │  │  Business    │  │ Performance  │  │ Error Rate   │       │ │
│  │  │  Metrics     │  │   Metrics    │  │   Metrics    │       │ │
│  │  │              │  │              │  │              │       │ │
│  │  │ • User       │  │ • Response   │  │ • 4xx/5xx    │       │ │
│  │  │   Signups    │  │   Time       │  │   Errors     │       │ │
│  │  │ • Orders     │  │ • DB Query   │  │ • Exception  │       │ │
│  │  │ • Revenue    │  │   Time       │  │   Count      │       │ │
│  │  └──────────────┘  └──────────────┘  └──────────────┘       │ │
│  └─────────────────────────────────────────────────────────────┘ │
│                                                                  │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │                    CloudWatch Alarms                        │ │
│  │                                                             │ │
│  │  ┌──────────────────────────────────────────────────────┐   │ │
│  │  │  Infrastructure Alarms                               │   │ │
│  │  │  • ECS CPU/Memory Utilization                        │   │ │
│  │  │  • RDS CPU/Connections                               │   │ │
│  │  │  • ALB Target Health                                 │   │ │
│  │  │  • ElastiCache Memory Usage                          │   │ │
│  │  └──────────────────────────────────────────────────────┘   │ │
│  │                               │                             │ │
│  │                               ▼                             │ │
│  │  ┌──────────────────────────────────────────────────────┐   │ │
│  │  │              SNS Topics                              │   │ │
│  │  │  • Critical Alerts → PagerDuty                       │   │ │
│  │  │  • Warning Alerts → Slack                            │   │ │
│  │  │  • Cost Alerts → Email                               │   │ │
│  │  └──────────────────────────────────────────────────────┘   │ │
│  └─────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────┘
```

### ダッシュボード構成
```
┌────────────────────────────────────────────────────────────────┐
│                      CloudWatch Dashboard                      │
│                                                                │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │                   System Overview                       │   │
│  │                                                         │   │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐   │   │
│  │  │ ECS Service  │  │ ALB Request  │  │ RDS Metrics  │   │   │
│  │  │   Health     │  │    Rate      │  │              │   │   │
│  │  │              │  │              │  │ • CPU Usage  │   │   │
│  │  │ • Running    │  │ • Req/Min    │  │ • Connections│   │   │
│  │  │   Tasks      │  │ • Success    │  │ • IOPS       │   │   │
│  │  │ • CPU Usage  │  │   Rate       │  │              │   │   │
│  │  └──────────────┘  └──────────────┘  └──────────────┘   │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │                 Application Metrics                     │   │
│  │                                                         │   │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐   │   │
│  │  │ Response     │  │ Error Rate   │  │ User Activity│   │   │
│  │  │   Times      │  │              │  │              │   │   │
│  │  │              │  │ • HTTP 4xx   │  │ • Active     │   │   │
│  │  │ • P50, P95   │  │ • HTTP 5xx   │  │   Sessions   │   │   │
│  │  │ • P99        │  │ • App Errors │  │ • Page Views │   │   │
│  │  │              │  │              │  │              │   │   │
│  │  └──────────────┘  └──────────────┘  └──────────────┘   │   │
│  └─────────────────────────────────────────────────────────┘   │
└────────────────────────────────────────────────────────────────┘
```

## 使用方法

### 基本的な使用例

#### アプリケーション監視設定
```hcl
module "cloudwatch" {
  source = "../../modules/cloudwatch"

  environment = "production"
  
  # ログループ設定
  log_groups = {
    ecs_app = {
      name              = "/aws/ecs/main-app"
      retention_in_days = 30
      
      # ログストリームの自動作成
      create_log_streams = true
      log_stream_names   = ["php", "nginx", "error"]
    }
    
    alb_access = {
      name              = "/aws/alb/access-logs"
      retention_in_days = 14
    }
    
    lambda_batch = {
      name              = "/aws/lambda/batch-processor"
      retention_in_days = 7
    }
  }
  
  # CloudWatchアラーム
  alarms = {
    # ECS高CPU使用率
    ecs_high_cpu = {
      alarm_name          = "ECS-HighCPU-${var.environment}"
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = "2"
      metric_name         = "CPUUtilization"
      namespace           = "AWS/ECS"
      period              = "300"
      statistic           = "Average"
      threshold           = "80"
      alarm_description   = "This metric monitors ECS CPU utilization"
      
      dimensions = {
        ServiceName = "main-app-service"
        ClusterName = "main-cluster"
      }
      
      alarm_actions = [
        aws_sns_topic.alerts.arn
      ]
    }
    
    # RDS接続数監視
    rds_connection_count = {
      alarm_name          = "RDS-HighConnections-${var.environment}"
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = "2"
      metric_name         = "DatabaseConnections"
      namespace           = "AWS/RDS"
      period              = "300"
      statistic           = "Average"
      threshold           = "80"
      
      dimensions = {
        DBClusterIdentifier = "aurora-cluster"
      }
    }
  }
  
  # カスタムメトリクス
  custom_metrics = {
    user_registrations = {
      namespace  = "Application/UserActivity"
      metric_name = "UserRegistrations"
      unit       = "Count"
    }
    
    order_total = {
      namespace  = "Application/Business"
      metric_name = "OrderTotal"
      unit       = "None"
    }
  }
}
```

#### ダッシュボード作成
```hcl
module "cloudwatch" {
  source = "../../modules/cloudwatch"

  environment = "production"
  
  # ダッシュボード設定
  dashboards = {
    main_dashboard = {
      dashboard_name = "${var.environment}-main-dashboard"
      
      dashboard_body = jsonencode({
        widgets = [
          {
            type   = "metric"
            x      = 0
            y      = 0
            width  = 12
            height = 6
            
            properties = {
              metrics = [
                ["AWS/ECS", "CPUUtilization", "ServiceName", "main-app-service"],
                ["AWS/ECS", "MemoryUtilization", "ServiceName", "main-app-service"]
              ]
              period = 300
              stat   = "Average"
              region = "ap-northeast-1"
              title  = "ECS Service Metrics"
            }
          },
          
          {
            type   = "log"
            x      = 0
            y      = 6
            width  = 24
            height = 6
            
            properties = {
              query   = "SOURCE '/aws/ecs/main-app' | fields @timestamp, @message | sort @timestamp desc | limit 100"
              region  = "ap-northeast-1"
              title   = "Recent Application Logs"
            }
          }
        ]
      })
    }
  }
}
```

## 入力変数

### 基本設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `environment` | string | - | 環境名（staging, production） |
| `aws_region` | string | `ap-northeast-1` | AWSリージョン |
| `tags` | map(string) | `{}` | 共通タグ |

### ログループ設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `log_groups` | map(object) | `{}` | ログループ設定マップ |
| `default_retention_days` | number | `14` | デフォルトログ保持期間 |
| `kms_key_id` | string | `""` | ログ暗号化用KMSキーID |

### アラーム設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `alarms` | map(object) | `{}` | アラーム設定マップ |
| `sns_topic_arns` | list(string) | `[]` | 通知先SNSトピックARN |
| `enable_ok_actions` | bool | `false` | OK状態での通知有効化 |

### ダッシュボード設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `dashboards` | map(object) | `{}` | ダッシュボード設定マップ |
| `dashboard_prefix` | string | `""` | ダッシュボード名プレフィックス |

### カスタムメトリクス
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `custom_metrics` | map(object) | `{}` | カスタムメトリクス設定 |
| `metric_filters` | map(object) | `{}` | ログメトリクスフィルター設定 |

## 出力値

| 出力名 | 説明 |
|--------|------|
| `log_group_names` | 作成されたログループ名リスト |
| `log_group_arns` | ログループARNマップ |
| `alarm_names` | 作成されたアラーム名リスト |
| `alarm_arns` | アラームARNマップ |
| `dashboard_urls` | ダッシュボードURLマップ |

## 監視項目

### インフラストラクチャメトリクス
```hcl
# ECS監視
locals {
  ecs_metrics = [
    {
      name      = "CPUUtilization"
      threshold = 80
      comparison = "GreaterThanThreshold"
    },
    {
      name      = "MemoryUtilization"
      threshold = 85
      comparison = "GreaterThanThreshold"
    },
    {
      name      = "RunningTaskCount"
      threshold = 1
      comparison = "LessThanThreshold"
    }
  ]
}

# RDS監視
locals {
  rds_metrics = [
    {
      name      = "CPUUtilization"
      threshold = 80
      comparison = "GreaterThanThreshold"
    },
    {
      name      = "DatabaseConnections"
      threshold = 80
      comparison = "GreaterThanThreshold"
    },
    {
      name      = "ReadLatency"
      threshold = 0.5
      comparison = "GreaterThanThreshold"
    }
  ]
}

# ALB監視
locals {
  alb_metrics = [
    {
      name      = "UnHealthyHostCount"
      threshold = 0
      comparison = "GreaterThanThreshold"
    },
    {
      name      = "HTTPCode_Target_5XX_Count"
      threshold = 10
      comparison = "GreaterThanThreshold"
    },
    {
      name      = "TargetResponseTime"
      threshold = 5
      comparison = "GreaterThanThreshold"
    }
  ]
}
```

### アプリケーションメトリクス
```hcl
# カスタムメトリクス設定
resource "aws_cloudwatch_log_metric_filter" "error_count" {
  name           = "ErrorCount"
  log_group_name = aws_cloudwatch_log_group.app.name
  pattern        = "[timestamp, request_id, ERROR]"
  
  metric_transformation {
    name      = "ApplicationErrors"
    namespace = "Application/Errors"
    value     = "1"
  }
}

# ビジネスメトリクス
resource "aws_cloudwatch_log_metric_filter" "user_signups" {
  name           = "UserSignups"
  log_group_name = aws_cloudwatch_log_group.app.name
  pattern        = "[timestamp, request_id, INFO, \"User registered\"]"
  
  metric_transformation {
    name      = "UserRegistrations"
    namespace = "Application/Business"
    value     = "1"
  }
}
```

## アラート通知

### SNS統合
```hcl
# 緊急アラート用SNStopic
resource "aws_sns_topic" "critical_alerts" {
  name = "${var.environment}-critical-alerts"
  
  # 暗号化設定
  kms_master_key_id = "alias/sns-${var.environment}"
}

# Slackへの通知
resource "aws_sns_topic_subscription" "slack_alerts" {
  topic_arn = aws_sns_topic.critical_alerts.arn
  protocol  = "https"
  endpoint  = var.slack_webhook_url
}

# メール通知
resource "aws_sns_topic_subscription" "email_alerts" {
  topic_arn = aws_sns_topic.critical_alerts.arn
  protocol  = "email"
  endpoint  = var.admin_email
}
```

### Lambda関数によるカスタム通知
```python
import json
import boto3
import requests

def lambda_handler(event, context):
    # CloudWatchアラームメッセージの解析
    message = json.loads(event['Records'][0]['Sns']['Message'])
    
    # Slack通知のフォーマット
    slack_message = {
        "text": f"🚨 {message['AlarmName']} - {message['NewStateValue']}",
        "attachments": [
            {
                "color": "danger" if message['NewStateValue'] == 'ALARM' else "good",
                "fields": [
                    {
                        "title": "Alarm Description",
                        "value": message['AlarmDescription'],
                        "short": False
                    },
                    {
                        "title": "Timestamp",
                        "value": message['StateChangeTime'],
                        "short": True
                    }
                ]
            }
        ]
    }
    
    # Slackに送信
    response = requests.post(
        os.environ['SLACK_WEBHOOK_URL'],
        json=slack_message
    )
    
    return {
        'statusCode': 200,
        'body': json.dumps('Notification sent successfully')
    }
```

## ログ分析

### CloudWatch Logs Insights
```sql
-- エラーログの分析
fields @timestamp, @message
| filter @message like /ERROR/
| stats count() by bin(5m)
| sort @timestamp desc

-- レスポンス時間の分析
fields @timestamp, @requestId, @duration
| filter @type = "REPORT"
| stats avg(@duration), max(@duration), min(@duration) by bin(5m)

-- ユーザーアクティビティ分析
fields @timestamp, userId, action
| filter action = "login"
| stats count() by userId
| sort count desc
| limit 20
```

### ログ集約とフィルタリング
```hcl
# アプリケーションエラーの集約
resource "aws_cloudwatch_log_metric_filter" "application_errors" {
  name           = "ApplicationErrors"
  log_group_name = aws_cloudwatch_log_group.app.name
  
  pattern = jsonencode({
    level = "ERROR"
  })
  
  metric_transformation {
    name      = "ErrorCount"
    namespace = "Application/Errors"
    value     = "1"
    
    default_value = "0"
  }
}

# 遅いクエリの検出
resource "aws_cloudwatch_log_metric_filter" "slow_queries" {
  name           = "SlowQueries"
  log_group_name = aws_cloudwatch_log_group.app.name
  
  pattern = "[timestamp, request_id, INFO, \"Query executed\", duration > 1000]"
  
  metric_transformation {
    name      = "SlowQueryCount"
    namespace = "Application/Performance"
    value     = "$duration"
  }
}
```

## 料金最適化

### ログ保持期間の最適化
| ログタイプ | 推奨保持期間 | 理由 |
|-----------|-------------|------|
| アプリケーションログ | 30日 | デバッグに必要 |
| ALBアクセスログ | 14日 | トラフィック分析用 |
| Lambda実行ログ | 7日 | 短期間のトラブルシューティング |
| セキュリティログ | 90日 | コンプライアンス要件 |

### コスト見積もり（東京リージョン）
| 項目 | 料金 | 月間使用量例 | 月額料金 |
|------|------|-------------|----------|
| ログデータ取り込み | $0.76/GB | 10GB | 約850円 |
| ログデータ保存 | $0.033/GB | 100GB | 約370円 |
| CloudWatchアラーム | $0.11/アラーム | 20個 | 約240円 |
| カスタムメトリクス | $0.34/メトリクス | 50個 | 約1,900円 |
| ダッシュボード | $3.44/月 | 3個 | 約1,150円 |
| **合計** | | | **約4,510円** |

## トラブルシューティング

### ログが表示されない
1. ログループの存在確認
```bash
aws logs describe-log-groups \
  --log-group-name-prefix "/aws/ecs/"
```

2. IAM権限の確認
```bash
aws logs describe-log-streams \
  --log-group-name "/aws/ecs/main-app"
```

### アラームが発火しない
1. メトリクスデータの確認
```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/ECS \
  --metric-name CPUUtilization \
  --start-time 2024-09-17T00:00:00Z \
  --end-time 2024-09-17T23:59:59Z \
  --period 300 \
  --statistics Average
```

2. アラーム設定の確認
```bash
aws cloudwatch describe-alarms \
  --alarm-names "ECS-HighCPU-production"
```

## ベストプラクティス

1. **ログ設計**
   - 構造化ログ（JSON形式）の使用
   - 適切なログレベル設定
   - 機密情報のマスキング

2. **メトリクス設計**
   - ビジネスメトリクスの追加
   - 適切なアラート閾値設定
   - 誤検知の最小化

3. **コスト管理**
   - 不要なログの削除
   - 適切な保持期間設定
   - ログフィルタリングの活用

## 関連リソース

- [AWS CloudWatch Documentation](https://docs.aws.amazon.com/cloudwatch/)
- [CloudWatch Logs Insights](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/AnalyzingLogData.html)
- [CloudWatch Pricing](https://aws.amazon.com/cloudwatch/pricing/)
- [Terraform AWS Provider - CloudWatch](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - 包括的な監視・アラート対応 |