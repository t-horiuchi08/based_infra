# IAM Module

このモジュールは、AWS Identity and Access Management (IAM) のロール・ポリシー・ユーザーを作成・管理するためのTerraformモジュールです。
各サービス（ECS、RDS、Lambda等）に必要な権限を最小権限の原則に基づいて提供し、セキュアなアクセス制御を実現します。

## 機能

- ECS タスク実行ロール・タスクロールの作成
- Lambda 実行ロールの作成
- サービス間連携用IAMロールの管理
- カスタムポリシーの作成・管理
- 最小権限の原則に基づく権限設定
- AssumeRole信頼関係の管理

## アーキテクチャ

### IAMロール構成
```
┌────────────────────────────────────────────────────────────────┐
│                         IAM Roles Architecture                 │
│                                                                │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │                   ECS Service Roles                      │  │
│  │                                                          │  │
│  │  ┌──────────────────┐  ┌──────────────────┐              │  │
│  │  │ Task Execution   │  │    Task Role     │              │  │
│  │  │      Role        │  │                  │              │  │
│  │  │                  │  │  Application     │              │  │
│  │  │ • ECR Pull       │  │  Specific        │              │  │
│  │  │ • CloudWatch     │  │  Permissions:    │              │  │
│  │  │   Logs           │  │  • S3 Access     │              │  │
│  │  │ • Secrets        │  │  • RDS Connect   │              │  │
│  │  │   Manager        │  │  • SES Send      │              │  │
│  │  │                  │  │  • SQS Access    │              │  │
│  │  └──────────────────┘  └──────────────────┘              │  │
│  └──────────────────────────────────────────────────────────┘  │
│                                                                │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │                   Lambda Service Roles                   │  │
│  │                                                          │  │
│  │  ┌──────────────────┐  ┌──────────────────┐              │  │
│  │  │   Batch          │  │   Notification   │              │  │
│  │  │  Processor       │  │    Handler       │              │  │
│  │  │                  │  │                  │              │  │
│  │  │ • S3 Read/Write  │  │ • SNS Publish    │              │  │
│  │  │ • DynamoDB       │  │ • SES Send       │              │  │
│  │  │ • CloudWatch     │  │ • CloudWatch     │              │  │
│  │  │                  │  │   Events         │              │  │
│  │  └──────────────────┘  └──────────────────┘              │  │
│  └──────────────────────────────────────────────────────────┘  │
│                                                                │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │                   Cross-Service Roles                    │  │
│  │                                                          │  │
│  │  ┌──────────────────┐  ┌──────────────────┐              │  │
│  │  │   CodeDeploy     │  │   CloudWatch     │              │  │
│  │  │     Role         │  │   Events Role    │              │  │
│  │  │                  │  │                  │              │  │
│  │  │ • ECS Deploy     │  │ • Lambda Invoke  │              │  │
│  │  │ • ALB Modify     │  │ • SNS Publish    │              │  │
│  │  └──────────────────┘  └──────────────────┘              │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────┘
```

### 権限階層
```
┌────────────────────────────────────────────────────────────────┐
│                      Permission Hierarchy                      │
│                                                                │
│  Management Layer (高権限)                                      │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  • Administrator Access (緊急時のみ)                      │   │
│  │  • Infrastructure Management (Terraform実行)             │   │
│  └─────────────────────────────────────────────────────────┘   │
│                               │                                │
│                               ▼                                │
│  Application Layer (中権限)                                     │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  • ECS Task Roles (アプリケーション固有権限)                │   │
│  │  • Lambda Execution Roles (関数固有権限)                  │   │
│  │  • CodeDeploy Service Roles (デプロイ権限)                │   │
│  └─────────────────────────────────────────────────────────┘   │
│                               │                                │
│                               ▼                                │
│  Infrastructure Layer (低権限)                                  │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  • Monitoring Roles (読み取り専用)                        │   │
│  │  • Backup Roles (特定リソースのみ)                         │   │
│  │  • Cross-Service Communication (内部通信のみ)             │   │
│  └─────────────────────────────────────────────────────────┘   │
└────────────────────────────────────────────────────────────────┘
```

## 使用方法

### 基本的な使用例

#### ECSタスク用IAMロール
```hcl
module "iam" {
  source = "../../modules/iam"

  environment = "production"
  
  # ECSタスク実行ロール
  create_ecs_task_execution_role = true
  ecs_task_execution_role_name   = "ecs-task-execution-role"
  
  # ECSタスクロール（アプリケーション用）
  create_ecs_task_role = true
  ecs_task_role_name   = "ecs-app-task-role"
  
  # アプリケーション用権限
  ecs_task_permissions = {
    s3_buckets = [
      "arn:aws:s3:::company-batch-production",
      "arn:aws:s3:::company-batch-production/*"
    ]
    
    ses_send_email = true
    
    secretsmanager_secrets = [
      "arn:aws:secretsmanager:ap-northeast-1:xxx:secret:db-password-xxx"
    ]
    
    sqs_queues = [
      "arn:aws:sqs:ap-northeast-1:xxx:batch-processing-queue"
    ]
  }
}
```

#### Lambda実行ロール
```hcl
module "iam" {
  source = "../../modules/iam"

  environment = "production"
  
  # Lambda関数用ロール
  lambda_functions = {
    batch_processor = {
      role_name = "lambda-batch-processor-role"
      permissions = {
        s3_read_write = ["company-batch-production"]
        dynamodb_tables = ["batch-status-table"]
        cloudwatch_logs = true
      }
    }
    
    notification_handler = {
      role_name = "lambda-notification-role"
      permissions = {
        ses_send_email = true
        sns_publish = ["notification-topic-arn"]
      }
    }
  }
}
```

#### カスタムポリシー作成
```hcl
module "iam" {
  source = "../../modules/iam"

  environment = "production"
  
  # カスタムポリシー
  custom_policies = {
    s3_batch_access = {
      name = "S3BatchProcessingPolicy"
      description = "Policy for batch processing S3 operations"
      
      policy_document = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Effect = "Allow"
            Action = [
              "s3:GetObject",
              "s3:PutObject",
              "s3:DeleteObject"
            ]
            Resource = [
              "arn:aws:s3:::company-batch-*/*"
            ]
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
| `aws_account_id` | string | - | AWSアカウントID |
| `aws_region` | string | `ap-northeast-1` | AWSリージョン |

### ECSロール設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `create_ecs_task_execution_role` | bool | `true` | ECSタスク実行ロール作成フラグ |
| `ecs_task_execution_role_name` | string | `${environment}-ecs-task-execution` | タスク実行ロール名 |
| `create_ecs_task_role` | bool | `true` | ECSタスクロール作成フラグ |
| `ecs_task_role_name` | string | `${environment}-ecs-task-role` | タスクロール名 |

### Lambda設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `create_lambda_execution_role` | bool | `false` | Lambda実行ロール作成フラグ |
| `lambda_role_name` | string | `${environment}-lambda-execution` | Lambda実行ロール名 |
| `lambda_functions` | map(object) | `{}` | Lambda関数別権限設定 |

### S3アクセス権限
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `s3_bucket_arns` | list(string) | `[]` | アクセス許可S3バケットARNリスト |
| `s3_read_only` | bool | `false` | S3読み取り専用フラグ |
| `s3_full_access_buckets` | list(string) | `[]` | フルアクセス許可バケットリスト |

### RDS接続権限
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `enable_rds_connect` | bool | `false` | RDS IAM認証有効化 |
| `rds_cluster_identifiers` | list(string) | `[]` | 接続許可クラスター識別子リスト |

### Secrets Manager権限
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `secretsmanager_secret_arns` | list(string) | `[]` | アクセス許可シークレットARNリスト |

## 出力値

| 出力名 | 説明 |
|--------|------|
| `ecs_task_execution_role_arn` | ECSタスク実行ロールARN |
| `ecs_task_role_arn` | ECSタスクロールARN |
| `lambda_execution_role_arn` | Lambda実行ロールARN |
| `custom_policy_arns` | カスタムポリシーARNマップ |
| `role_names` | 作成されたロール名リスト |

## セキュリティ機能

### 最小権限の原則
```hcl
# リソースベースの細かい権限制御
data "aws_iam_policy_document" "s3_specific_access" {
  statement {
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject"
    ]
    resources = [
      "arn:aws:s3:::${var.bucket_name}/uploads/*",
      "arn:aws:s3:::${var.bucket_name}/processed/*"
    ]
  }
  
  # 特定のプレフィックスのみアクセス許可
  statement {
    effect = "Deny"
    actions = ["s3:*"]
    resources = [
      "arn:aws:s3:::${var.bucket_name}/sensitive/*"
    ]
  }
}
```

### 条件付きアクセス
```hcl
# VPCエンドポイント経由のみアクセス許可
data "aws_iam_policy_document" "vpc_endpoint_only" {
  statement {
    effect = "Allow"
    actions = ["s3:*"]
    resources = ["*"]
    
    condition {
      test     = "StringEquals"
      variable = "aws:SourceVpce"
      values   = [var.vpc_endpoint_id]
    }
  }
}
```

### ロール信頼関係
```hcl
# ECSタスクのみがAssumeRole可能
data "aws_iam_policy_document" "ecs_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
    
    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [var.aws_account_id]
    }
  }
}
```

## 監視・監査

### CloudTrail連携
```hcl
# IAM操作の監査ログ
resource "aws_cloudwatch_log_group" "iam_audit" {
  name              = "/aws/iam/audit-${var.environment}"
  retention_in_days = 90
}

# 権限変更の通知
resource "aws_cloudwatch_event_rule" "iam_policy_changes" {
  name        = "iam-policy-changes"
  description = "Capture IAM policy changes"
  
  event_pattern = jsonencode({
    source      = ["aws.iam"]
    detail-type = ["AWS API Call via CloudTrail"]
    detail = {
      eventName = [
        "AttachRolePolicy",
        "DetachRolePolicy",
        "PutRolePolicy",
        "DeleteRolePolicy"
      ]
    }
  })
}
```

### Access Analyzer
```hcl
# 外部アクセスの検出
resource "aws_accessanalyzer_analyzer" "main" {
  analyzer_name = "${var.environment}-access-analyzer"
  type         = "ACCOUNT"
  
  tags = {
    Environment = var.environment
    Purpose     = "SecurityAudit"
  }
}
```

### 権限使用状況の確認
```bash
# 未使用権限の確認
aws iam generate-service-last-accessed-details \
  --arn arn:aws:iam::123456789012:role/MyRole

# アクセスキーの最終使用
aws iam get-access-key-last-used \
  --access-key-id AKIAIOSFODNN7EXAMPLE
```

## ベストプラクティス

### 1. ロール命名規則
```hcl
# 環境-サービス-目的-role の形式
locals {
  role_naming = {
    ecs_execution = "${var.environment}-ecs-execution-role"
    ecs_task      = "${var.environment}-${var.service_name}-task-role"
    lambda        = "${var.environment}-${var.function_name}-lambda-role"
  }
}
```

### 2. ポリシー分離
```hcl
# 機能別にポリシーを分離
resource "aws_iam_role" "ecs_task" {
  name               = var.role_name
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json
}

# 基本権限（すべてのタスクに必要）
resource "aws_iam_role_policy_attachment" "ecs_basic" {
  role       = aws_iam_role.ecs_task.name
  policy_arn = aws_iam_policy.ecs_basic_permissions.arn
}

# アプリケーション固有権限
resource "aws_iam_role_policy_attachment" "app_specific" {
  count      = var.enable_app_permissions ? 1 : 0
  role       = aws_iam_role.ecs_task.name
  policy_arn = aws_iam_policy.app_specific_permissions.arn
}
```

### 3. 定期的な権限見直し
```hcl
# 権限の有効期限設定
resource "aws_iam_role" "temporary" {
  name               = "temp-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  max_session_duration = 3600  # 1時間で自動失効
  
  tags = {
    ExpiryDate = "2024-12-31"
    Purpose    = "TemporaryAccess"
  }
}
```

## トラブルシューティング

### アクセス拒否エラー
1. IAMポリシーシミュレーターで権限確認
```bash
aws iam simulate-principal-policy \
  --policy-source-arn arn:aws:iam::123456789012:role/MyRole \
  --action-names s3:GetObject \
  --resource-arns arn:aws:s3:::mybucket/mykey
```

2. CloudTrailでAPI呼び出し確認
```bash
aws logs filter-log-events \
  --log-group-name CloudTrail/IAMEvents \
  --filter-pattern "{ $.errorCode = \"AccessDenied\" }"
```

### AssumeRoleエラー
```bash
# 信頼関係の確認
aws iam get-role --role-name MyRole \
  --query 'Role.AssumeRolePolicyDocument'

# MFA要求の確認
aws sts get-caller-identity
```

## 料金

IAMサービス自体は基本無料ですが、以下の追加機能には料金が発生：

| 項目 | 料金 | 説明 |
|------|------|------|
| Access Analyzer | $0.10/アナライザー/月 | 外部アクセス分析 |
| CloudTrail | $2.00/100,000イベント | API呼び出しログ |
| AWS Config | $0.003/設定項目/月 | コンプライアンス監視 |

## 関連リソース

- [AWS IAM Documentation](https://docs.aws.amazon.com/iam/)
- [IAM Best Practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
- [Policy Language Reference](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_grammar.html)
- [Terraform AWS Provider - IAM](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - ECS・Lambda・サービス間連携対応 |