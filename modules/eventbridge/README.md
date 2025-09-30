# AWS EventBridge Module

このモジュールは、AWS EventBridge（CloudWatch Events）を使用してスケジュールされたタスク実行を管理するためのTerraformモジュールです。
t-hpサービスで使用される定期的な在庫差分取得バッチジョブを想定して設計されています。

## 機能

- Cron式によるスケジュール実行
- ECS Fargateタスクとの統合
- カスタムコマンド実行対応
- 平日営業時間での実行制御
- IAMロールによる安全な実行
- コンテナオーバーライド機能

## アーキテクチャ

### EventBridge スケジューラアーキテクチャ
```
┌────────────────────────────────────────────────────────────────┐
│                    AWS EventBridge                             │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │                 Event Rule                               │  │
│  │                                                          │  │
│  │  Name: get-diff-stock                                    │  │
│  │  Schedule: cron(0 8-18 ? * 2-6 *)                        │  │
│  │  Description: 平日8:00～18:00、1時間おき                    │  │
│  │                                                          │  │
│  │  ┌─────────────────────────────────────────────────────┐ │  │
│  │  │              Cron Expression                        │ │  │
│  │  │                                                     │ │  │
│  │  │ • Minutes: 0 (毎時0分)                               │ │  │
│  │  │ • Hours: 8-18 (8時から18時まで)                       │ │  │
│  │  │ • Day of month: ? (指定なし)                         │ │  │
│  │  │ • Month: * (全月)                                   │ │  │
│  │  │ • Day of week: 2-6 (月曜日から金曜日)                 │ │  │
│  │  │ • Year: * (全年)                                    │ │  │
│  │  └────────────────────────────────────────────────────┘ │  │
│  └─────────────────────────────────────────────────────────┘  │
│                                │                              │
│                                ▼ Trigger                      │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                 Event Target                             │ │
│  │                                                          │ │
│  │  Type: ECS Task                                          │ │
│  │  Cluster: ECS Cluster ARN                                │ │
│  │  Task Definition: App Task Definition                    │ │
│  │  Launch Type: FARGATE                                    │ │
│  │  Role: EventBridge ECS Role                              │ │
│  │                                                          │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │           Network Configuration                     │ │ │
│  │  │                                                     │ │ │
│  │  │ • Subnets: Private Subnet IDs                       │ │ │
│  │  │ • Security Groups: Batch Security Group             │ │ │
│  │  │ • Assign Public IP: false                           │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  │                                                          │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │          Container Overrides                        │ │ │
│  │  │                                                     │ │ │
│  │  │ Container: batch-php                                │ │ │
│  │  │ Command: ["php", "artisan", "inventory:fetch-diff"] │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
└───────────────────────────────────────────────────────────────┘
                                │
                                ▼ Execute Task
┌────────────────────────────────────────────────────────────────┐
│                      ECS Fargate                               │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │                   ECS Cluster                             │ │
│  │  ┌──────────────────────────────────────────────────────┐ │ │
│  │  │                Fargate Task                          │ │ │
│  │  │                                                      │ │ │
│  │  │  ┌─────────────────────────────────────────────────┐ │ │ │
│  │  │  │              Batch Container                    │ │ │ │
│  │  │  │                                                 │ │ │ │
│  │  │  │ • Image: Laravel Application                    │ │ │ │
│  │  │  │ • Command: php artisan inventory:fetch-diff     │ │ │ │
│  │  │  │ • CPU: 512                                      │ │ │ │
│  │  │  │ • Memory: 1024                                  │ │ │ │
│  │  │  │ • Network Mode: awsvpc                          │ │ │ │
│  │  │  └─────────────────────────────────────────────────┘ │ │ │
│  │  └──────────────────────────────────────────────────────┘ │ │
│  └───────────────────────────────────────────────────────────┘ │
└────────────────────────────────────────────────────────────────┘
```

### 実行フロー
```
┌──────────────────────────────────────────────────────────────┐
│                     Execution Flow                           │
│                                                              │
│  Time: 平日8:00, 9:00, 10:00...18:00                          │
│                                │                             │
│                                ▼                             │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │              EventBridge Rule                           │ │
│  │         cron(0 8-18 ? * 2-6 *)                          │ │
│  └─────────────────────────────────────────────────────────┘ │
│                                │                             │
│                                ▼                             │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │               IAM Role Check                            │ │
│  │       eventbridge-ecs-role permissions                  │ │
│  └─────────────────────────────────────────────────────────┘ │
│                                │                             │
│                                ▼                             │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │             ECS Task Launch                             │ │
│  │                                                         │ │
│  │  1. Create Fargate Task                                 │ │
│  │  2. Download Container Image                            │ │
│  │  3. Start Container                                     │ │
│  │  4. Execute Command Override                            │ │
│  └─────────────────────────────────────────────────────────┘ │
│                                │                             │
│                                ▼                             │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │            Batch Processing                             │ │
│  │                                                         │ │
│  │  1. Connect to Database                                 │ │
│  │  2. Fetch External API Data                             │ │
│  │  3. Calculate Stock Differences                         │ │
│  │  4. Update Database Records                             │ │
│  │  5. Generate Reports/Logs                               │ │
│  └─────────────────────────────────────────────────────────┘ │
│                                │                             │
│                                ▼                             │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │              Task Cleanup                               │ │
│  │                                                         │ │
│  │  1. Stop Container                                      │ │
│  │  2. Release Resources                                   │ │
│  │  3. Log Execution Results                               │ │
│  │  4. Send Notifications (if configured)                  │ │
│  └─────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────┘
```

## 使用方法

### 基本的な使用例

#### Production環境
```hcl
module "eventbridge" {
  source = "../../modules/eventbridge"

  environment = "production"
  
  # ECS設定
  ecs_cluster_arn                = module.ecs.cluster_arn
  ecs_app_task_definition_arn    = module.ecs.app_task_definition_arn
  
  # ネットワーク設定
  private_subnet_ids             = module.vpc.private_subnet_ids
  service_security_group__batch  = module.sg.batch_security_group_id
  
  # IAM設定
  eventbridge_ecs_role_arn       = module.iam.eventbridge_ecs_role_arn
  
  # コンテナ設定
  ecs_container_name__batch_php  = "batch-php"
}
```

#### Staging環境
```hcl
module "eventbridge" {
  source = "../../modules/eventbridge"

  environment = "staging"
  
  # ECS設定
  ecs_cluster_arn                = module.ecs.cluster_arn
  ecs_app_task_definition_arn    = module.ecs.app_task_definition_arn
  
  # ネットワーク設定
  private_subnet_ids             = module.vpc.private_subnet_ids
  service_security_group__batch  = module.sg.batch_security_group_id
  
  # IAM設定
  eventbridge_ecs_role_arn       = module.iam.eventbridge_ecs_role_arn
  
  # コンテナ設定
  ecs_container_name__batch_php  = "batch-php"
}
```

### カスタムスケジュール設定例

```hcl
# 15分ごとの実行（営業時間内）
resource "aws_cloudwatch_event_rule" "frequent_sync" {
  name                = "${var.environment}-frequent-sync"
  description         = "15分ごとの在庫同期"
  schedule_expression = "cron(0/15 8-18 ? * 2-6 *)"
}

# 深夜バッチ（毎日1回）
resource "aws_cloudwatch_event_rule" "daily_batch" {
  name                = "${var.environment}-daily-batch"
  description         = "深夜バッチ処理"
  schedule_expression = "cron(0 2 * * ? *)"
}

# 月次レポート（月初）
resource "aws_cloudwatch_event_rule" "monthly_report" {
  name                = "${var.environment}-monthly-report"
  description         = "月次レポート生成"
  schedule_expression = "cron(0 6 1 * ? *)"
}
```

### IAMロール設定例

```hcl
# EventBridge用のIAMロール
resource "aws_iam_role" "eventbridge_ecs_role" {
  name = "${var.environment}-eventbridge-ecs-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "events.amazonaws.com"
        }
      }
    ]
  })
}

# ECS タスク実行権限
resource "aws_iam_role_policy" "eventbridge_ecs_policy" {
  name = "${var.environment}-eventbridge-ecs-policy"
  role = aws_iam_role.eventbridge_ecs_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ecs:RunTask"
        ]
        Resource = [
          var.ecs_app_task_definition_arn
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "iam:PassRole"
        ]
        Resource = [
          "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${var.environment}-ecs-task-role",
          "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${var.environment}-ecs-execution-role"
        ]
      }
    ]
  })
}
```

### Laravel Artisan コマンド実装例

```php
<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use App\Services\InventoryService;
use Illuminate\Support\Facades\Log;

class FetchInventoryDiff extends Command
{
    protected $signature = 'inventory:fetch-diff {--dry-run : ドライラン実行}';
    protected $description = '在庫差分を取得し、データベースを更新する';

    private InventoryService $inventoryService;

    public function __construct(InventoryService $inventoryService)
    {
        parent::__construct();
        $this->inventoryService = $inventoryService;
    }

    public function handle()
    {
        $isDryRun = $this->option('dry-run');
        
        $this->info('在庫差分取得バッチを開始します...');
        
        try {
            $startTime = microtime(true);
            
            // 外部APIから最新の在庫情報を取得
            $this->info('外部APIから在庫情報を取得中...');
            $latestInventory = $this->inventoryService->fetchLatestInventory();
            
            // 現在のDBの在庫情報と比較
            $this->info('在庫差分を計算中...');
            $differences = $this->inventoryService->calculateDifferences($latestInventory);
            
            $this->info(sprintf('差分が見つかりました: %d 件', count($differences)));
            
            if (!$isDryRun) {
                // データベースを更新
                $this->info('データベースを更新中...');
                $updatedCount = $this->inventoryService->updateInventory($differences);
                
                // 通知を送信（必要に応じて）
                if ($updatedCount > 0) {
                    $this->inventoryService->sendUpdateNotification($updatedCount);
                }
                
                $this->info(sprintf('更新完了: %d 件のレコードを更新しました', $updatedCount));
            } else {
                $this->warn('ドライラン実行のため、実際の更新は行いませんでした');
                foreach ($differences as $diff) {
                    $this->line(sprintf(
                        'SKU: %s, 変更前: %d, 変更後: %d',
                        $diff['sku'],
                        $diff['old_quantity'],
                        $diff['new_quantity']
                    ));
                }
            }
            
            $executionTime = round(microtime(true) - $startTime, 2);
            $this->info(sprintf('バッチ処理完了 (実行時間: %s秒)', $executionTime));
            
            Log::info('Inventory diff batch completed', [
                'execution_time' => $executionTime,
                'differences_count' => count($differences),
                'updated_count' => $isDryRun ? 0 : ($updatedCount ?? 0),
                'dry_run' => $isDryRun
            ]);
            
            return Command::SUCCESS;
            
        } catch (\Exception $e) {
            $this->error('バッチ処理中にエラーが発生しました: ' . $e->getMessage());
            
            Log::error('Inventory diff batch failed', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            
            return Command::FAILURE;
        }
    }
}
```

### 複数コマンドの実行設定

```hcl
# 複数のバッチジョブを実行するターゲット
resource "aws_cloudwatch_event_target" "multi_command_target" {
  rule     = aws_cloudwatch_event_rule.daily_batch.name
  arn      = var.ecs_cluster_arn
  role_arn = var.eventbridge_ecs_role_arn

  ecs_target {
    task_definition_arn = var.ecs_app_task_definition_arn
    launch_type         = "FARGATE"
    
    network_configuration {
      subnets          = var.private_subnet_ids
      security_groups  = [var.service_security_group__batch]
      assign_public_ip = false
    }
  }

  input = jsonencode({
    containerOverrides = [
      {
        name = "${var.environment}-${var.ecs_container_name__batch_php}"
        command = [
          "sh", "-c",
          "php artisan inventory:fetch-diff && php artisan reports:generate && php artisan cache:clear"
        ]
      }
    ]
  })
}
```

## 入力変数

| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `environment` | string | - | 環境名（staging, production） |
| `ecs_cluster_arn` | string | - | ECS クラスター ARN |
| `ecs_app_task_definition_arn` | string | - | ECS タスク定義 ARN |
| `private_subnet_ids` | list(string) | - | プライベートサブネット ID リスト |
| `service_security_group__batch` | string | - | バッチ処理用セキュリティグループ ID |
| `eventbridge_ecs_role_arn` | string | - | EventBridge ECS 実行ロール ARN |
| `ecs_container_name__batch_php` | string | - | バッチ処理用コンテナ名 |

## 出力値

このモジュールには出力値は定義されていません。

## セキュリティ機能

### IAM権限制御
- **最小権限の原則**: 必要最小限のECS実行権限のみ付与
- **ロール分離**: EventBridge専用のIAMロール使用
- **リソース制限**: 特定のタスク定義のみ実行可能

### ネットワークセキュリティ
- **プライベートサブネット**: パブリックアクセスなしでの実行
- **セキュリティグループ**: バッチ処理専用のファイアウォール設定
- **VPC内実行**: 外部ネットワークからの隔離

### 実行制御
```hcl
# セキュリティ強化されたIAMポリシー例
data "aws_iam_policy_document" "eventbridge_security_policy" {
  statement {
    effect = "Allow"
    actions = [
      "ecs:RunTask"
    ]
    resources = [
      var.ecs_app_task_definition_arn
    ]
    
    condition {
      test     = "ArnEquals"
      variable = "ecs:cluster"
      values   = [var.ecs_cluster_arn]
    }
  }

  statement {
    effect = "Allow"
    actions = [
      "iam:PassRole"
    ]
    resources = [
      aws_iam_role.ecs_task_role.arn,
      aws_iam_role.ecs_execution_role.arn
    ]
    
    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["ecs-tasks.amazonaws.com"]
    }
  }
}
```

## パフォーマンス最適化

### リソース設定の最適化
- **CPU/メモリ**: バッチ処理に適したリソース配分
- **ネットワーク**: VPC内での高速通信
- **ストレージ**: 一時的なデータ処理用の最適化

### スケジュール最適化
```hcl
# 処理負荷を分散するスケジュール例
resource "aws_cloudwatch_event_rule" "optimized_schedule" {
  # 営業時間中は1時間おき、営業時間外は3時間おき
  name                = "${var.environment}-optimized-inventory-sync"
  schedule_expression = "cron(0 8-18 ? * 2-6 *)"  # 営業時間
}

resource "aws_cloudwatch_event_rule" "off_hours_schedule" {
  name                = "${var.environment}-off-hours-sync"
  schedule_expression = "cron(0 0/3 * * ? *)"  # 営業時間外
}
```

### バッチ処理の最適化
```php
// Laravel での最適化例
class FetchInventoryDiff extends Command
{
    public function handle()
    {
        // メモリ使用量を最適化
        ini_set('memory_limit', '512M');
        
        // チャンク単位での処理
        $this->inventoryService->fetchInventoryInChunks(1000, function ($chunk) {
            $this->processInventoryChunk($chunk);
            
            // メモリリーク対策
            gc_collect_cycles();
        });
    }

    private function processInventoryChunk($items)
    {
        // バッチ処理でデータベース更新効率化
        DB::transaction(function () use ($items) {
            foreach ($items as $item) {
                // 効率的な更新処理
            }
        });
    }
}
```

## 監視・アラート

### CloudWatch メトリクス

#### EventBridge メトリクス
- **InvocationsCount**: 実行回数
- **FailedInvocationsCount**: 失敗回数
- **SuccessfulInvocationsCount**: 成功回数

#### アラーム設定例
```hcl
# バッチ実行失敗アラーム
resource "aws_cloudwatch_metric_alarm" "batch_failure_alarm" {
  alarm_name          = "${var.environment}-batch-execution-failures"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "FailedInvocations"
  namespace           = "AWS/Events"
  period              = "300"
  statistic           = "Sum"
  threshold           = "0"
  alarm_description   = "EventBridge batch execution failed"
  
  dimensions = {
    RuleName = aws_cloudwatch_event_rule.get_diff_stock.name
  }
}

# ECS タスク失敗アラーム
resource "aws_cloudwatch_metric_alarm" "ecs_task_failure_alarm" {
  alarm_name          = "${var.environment}-ecs-batch-task-failures"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "RunningTaskCount"
  namespace           = "AWS/ECS"
  period              = "300"
  statistic           = "Average"
  threshold           = "5"  # 5つ以上のタスクが同時実行されている場合
  alarm_description   = "Too many batch tasks running simultaneously"
  
  dimensions = {
    ServiceName = "batch-service"
    ClusterName = var.ecs_cluster_name
  }
}
```

### カスタムメトリクス
```php
// Laravel でのカスタムメトリクス送信
use Aws\CloudWatch\CloudWatchClient;

class InventoryService
{
    private CloudWatchClient $cloudWatch;

    public function sendMetrics(int $processedItems, float $executionTime)
    {
        $this->cloudWatch->putMetricData([
            'Namespace' => 'CustomApp/InventoryBatch',
            'MetricData' => [
                [
                    'MetricName' => 'ProcessedItems',
                    'Value' => $processedItems,
                    'Unit' => 'Count',
                    'Dimensions' => [
                        ['Name' => 'Environment', 'Value' => config('app.env')]
                    ]
                ],
                [
                    'MetricName' => 'ExecutionTime',
                    'Value' => $executionTime,
                    'Unit' => 'Seconds',
                    'Dimensions' => [
                        ['Name' => 'Environment', 'Value' => config('app.env')]
                    ]
                ]
            ]
        ]);
    }
}
```

## コスト見積もり

### EventBridge 料金体系
- **カスタムイベント**: $1.00/100万イベント
- **スケジュールイベント**: 無料（最初の100万イベント/月）

### ECS Fargate 料金体系
- **vCPU**: $0.04048/vCPU/時間
- **メモリ**: $0.004445/GB/時間

### 環境別コスト見積もり

#### Production環境（平日11時間×5日＝週55回実行）
- **EventBridge**: 無料（月間240回程度）
- **ECS Fargate**: 0.5 vCPU、1GB、実行時間5分の場合
  - CPU: $0.04048 × 0.5 × (5/60) × 240 = $4.05/月
  - Memory: $0.004445 × 1 × (5/60) × 240 = $0.89/月
- **合計**: 約$5/月

#### Staging環境（同様の実行頻度）
- **EventBridge**: 無料
- **ECS Fargate**: 同上
- **合計**: 約$5/月

### コスト最適化のヒント
1. **適切なリソースサイズ**: 処理に必要最小限のCPU/メモリ
2. **実行時間短縮**: 効率的なバッチ処理実装
3. **スケジュール最適化**: 不要な実行の削除
4. **Spot インスタンス**: 可能であればSpot料金の活用

## トラブルシューティング

### よくある問題と解決方法

#### 1. タスクが実行されない
```bash
# EventBridge ルールの確認
aws events describe-rule --name staging-get-diff-stock

# ECS クラスターの状態確認
aws ecs describe-clusters --clusters your-cluster-name

# IAM ロール権限の確認
aws iam get-role-policy --role-name eventbridge-ecs-role --policy-name eventbridge-ecs-policy
```

#### 2. タスクが失敗する
```bash
# ECS タスクログの確認
aws logs get-log-events \
  --log-group-name /ecs/batch-app \
  --log-stream-name ecs/batch-php/task-id

# タスク実行履歴の確認
aws ecs list-tasks --cluster your-cluster --service-name batch-service --desired-status STOPPED
```

#### 3. ネットワークエラー
```bash
# セキュリティグループの確認
aws ec2 describe-security-groups --group-ids sg-xxxxxxxxx

# サブネットルートテーブルの確認
aws ec2 describe-route-tables --filters "Name=association.subnet-id,Values=subnet-xxxxxxxxx"
```

#### 4. コンテナオーバーライドが効かない
```bash
# タスク定義の確認
aws ecs describe-task-definition --task-definition your-task-definition

# EventBridge ターゲットの設定確認
aws events list-targets-by-rule --rule staging-get-diff-stock
```

### デバッグツール

#### 手動実行テスト
```bash
# EventBridge ルールの手動実行
aws events put-events --entries Source=manual.test,DetailType="Test Event",Detail="{}"

# ECS タスクの直接実行
aws ecs run-task \
  --cluster your-cluster \
  --task-definition your-task-definition \
  --overrides '{"containerOverrides":[{"name":"batch-php","command":["php","artisan","inventory:fetch-diff","--dry-run"]}]}' \
  --network-configuration 'awsvpcConfiguration={subnets=["subnet-xxx"],securityGroups=["sg-xxx"],assignPublicIp="DISABLED"}'
```

## ベストプラクティス

### スケジュール設計
1. **営業時間考慮**: ビジネス要件に合わせた実行時間設定
2. **処理時間重複回避**: 前回の処理完了を確認してから次回実行
3. **祝日対応**: 必要に応じて祝日スケジュールの考慮
4. **タイムゾーン**: UTCでの設定に注意

### エラーハンドリング
1. **リトライ機構**: 一時的な障害に対する自動リトライ
2. **デッドレターキュー**: 失敗したジョブの蓄積と分析
3. **ログ記録**: 詳細な実行ログの出力
4. **アラート**: 異常時の即座通知

### パフォーマンス
1. **リソース最適化**: 処理内容に適したCPU/メモリ設定
2. **バッチサイズ**: 適切なチャンクサイズでの処理
3. **データベース最適化**: 効率的なクエリとインデックス使用
4. **メモリ管理**: ガベージコレクションの適切な実行

### セキュリティ
1. **最小権限**: 必要最小限のIAM権限設定
2. **ネットワーク分離**: プライベートサブネットでの実行
3. **データ暗号化**: 機密データの適切な暗号化
4. **ログセキュリティ**: 機密情報のログ出力回避

## 関連リソース

### AWS Documentation
- [Amazon EventBridge User Guide](https://docs.aws.amazon.com/eventbridge/)
- [EventBridge Schedule Expressions](https://docs.aws.amazon.com/eventbridge/latest/userguide/scheduled-events.html)
- [ECS Fargate with EventBridge](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/scheduled-tasks.html)

### Terraform Documentation
- [AWS Provider - EventBridge Rule](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_event_rule)
- [AWS Provider - EventBridge Target](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_event_target)

### Cron式リファレンス
- [AWS Cron Expressions](https://docs.aws.amazon.com/eventbridge/latest/userguide/scheduled-events.html#cron-expressions)
- [Cron Expression Generator](https://crontab.guru/)

### Laravel Artisan Commands
- [Laravel Console Commands](https://laravel.com/docs/artisan)
- [Laravel Queues](https://laravel.com/docs/queues)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - 在庫差分取得バッチジョブ対応 |