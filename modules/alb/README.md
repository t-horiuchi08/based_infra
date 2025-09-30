# ALB (Application Load Balancer) Module

このモジュールは、AWS Application Load Balancer (ALB) とNetwork Load Balancer (NLB) を作成・管理するためのTerraformモジュールです。
複数のアプリケーション（メインアプリ、T-Pocket、T-HP）へのトラフィック分散とSSL/TLS終端を提供します。

## 機能

- Application Load Balancerの作成と管理
- Network Load Balancer（Staging環境）の作成
- 複数ターゲットグループの管理
- SSL/TLS証明書の統合（ACM）
- ホストベースルーティング
- HTTP→HTTPSリダイレクト
- ヘルスチェック設定
- Elastic IP割り当て（NLB用）

## アーキテクチャ

### ALB構成図
```
                        Internet
                            │
                            ▼
                    ┌───────────────┐
                    │   Route 53    │
                    └───────┬───────┘
                            │
                ┌───────────▼───────────┐
                │    ALB (Public)       │
                │                       │
                │  Listeners:           │
                │  • HTTP (80) → HTTPS  │
                │  • HTTPS (443)        │
                └───────────┬───────────┘
                            │
        ┌───────────────────┼────────────────────┐
        │                   │                    │
        ▼                   ▼                    ▼
┌───────────────┐    ┌───────────────┐    ┌────────────────┐
│  Target Group │    │  Target Group │    │  Target Group  │
│   Main App    │    │   T-Pocket    │    │     T-HP       │
└──────┬────────┘    └──────┬────────┘    └───────┬────────┘
       │                    │                     │
   ┌───▼───┐            ┌───▼───┐            ┌────▼────┐
   │  ECS  │            │  ECS  │            │   ECS   │
   │ Tasks │            │ Tasks │            │  Tasks  │
   └───────┘            └───────┘            └─────────┘
```

### ルーティング構成
```
┌───────────────────────────────────────────────────────────┐
│                    ALB Routing Rules                      │
├───────────────────────────────────────────────────────────┤
│                                                           │
│  HTTPS Listener (443):                                    │
│  ┌─────────────────────────────────────────────────────┐  │
│  │ Host: t-sample.com                                  │  │
│  │ → Target Group: main-app-tg                         │  │
│  │ → ECS Service: main-app                             │  │
│  └─────────────────────────────────────────────────────┘  │
│                                                           │
│  ┌─────────────────────────────────────────────────────┐  │
│  │ Host: t-pocket.jp                                   │  │
│  │ → Target Group: t-pocket-tg                         │  │
│  │ → ECS Service: t-pocket                             │  │
│  └─────────────────────────────────────────────────────┘  │
│                                                           │
│  ┌─────────────────────────────────────────────────────┐  │
│  │ Host: admin.flooring.tajima.jp                      │  │
│  │ → Target Group: t-hp-admin-tg                       │  │
│  │ → ECS Service: t-hp-admin                           │  │
│  └─────────────────────────────────────────────────────┘  │
│                                                           │
│  ┌─────────────────────────────────────────────────────┐  │
│  │ Host: flooring.tajima.jp                            │  │
│  │ → Target Group: t-hp-front-tg                       │  │
│  │ → ECS Service: t-hp-front                           │  │
│  └─────────────────────────────────────────────────────┘  │
│                                                           │
│  HTTP Listener (80):                                      │
│  └─ Redirect all to HTTPS (301)                           │
└───────────────────────────────────────────────────────────┘
```

## 使用方法

### 基本的な使用例

#### Production環境（Multi-AZ構成）
```hcl
module "alb" {
  source = "../../modules/alb"

  environment = "production"
  
  # ALB設定
  alb_name = "production-alb"
  
  # ネットワーク設定
  vpc_id             = "vpc-xxx"
  public_subnet_ids  = ["subnet-pub-a", "subnet-pub-c"]
  
  # セキュリティグループ
  alb_security_group_id = "sg-alb123"
  
  # SSL証明書（ACM）
  certificate_arns = [
    "arn:aws:acm:ap-northeast-1:xxx:certificate/main-cert",
    "arn:aws:acm:ap-northeast-1:xxx:certificate/wildcard-cert"
  ]
  
  # ターゲットグループ設定
  target_groups = {
    main_app = {
      port              = 80
      health_check_path = "/health"
      health_check_interval = 30
    }
    t_pocket = {
      port              = 80
      health_check_path = "/api/health"
      health_check_interval = 60
    }
    t_hp_admin = {
      port              = 80
      health_check_path = "/admin/health"
      health_check_interval = 60
    }
    t_hp_front = {
      port              = 80
      health_check_path = "/"
      health_check_interval = 60
    }
  }
  
  # ルーティングルール
  routing_rules = {
    "www.example.com"       = "main_app"
    "t-pocket.example.com"  = "t_pocket"
    "admin.t-hp.example.com" = "t_hp_admin"
    "t-hp.example.com"      = "t_hp_front"
  }
}
```

#### Staging環境（NLB併用構成）
```hcl
module "alb" {
  source = "../../modules/alb"

  environment = "staging"
  
  # ALB設定
  alb_name = "staging-alb"
  
  # NLB設定（Staging環境のみ）
  create_nlb = true
  nlb_name   = "staging-nlb"
  elastic_ips = ["eip-xxx", "eip-yyy"]
  
  # ネットワーク設定
  vpc_id            = "vpc-xxx"
  public_subnet_ids = ["subnet-pub-a"]
  
  # SSL証明書（自己署名も可）
  certificate_arns = [
    "arn:aws:acm:ap-northeast-1:xxx:certificate/staging-cert"
  ]
  
  # シンプルなターゲットグループ設定
  target_groups = {
    main_app = {
      port              = 80
      health_check_path = "/health"
    }
  }
}
```

## 入力変数

### 基本設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `environment` | string | - | 環境名（staging, production） |
| `alb_name` | string | - | ALBの名前 |
| `internal` | bool | `false` | 内部ALBフラグ |
| `enable_deletion_protection` | bool | `false` | 削除保護の有効化 |
| `enable_http2` | bool | `true` | HTTP/2の有効化 |
| `idle_timeout` | number | `60` | アイドルタイムアウト（秒） |

### ネットワーク設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `vpc_id` | string | - | VPC ID |
| `public_subnet_ids` | list(string) | - | パブリックサブネットIDリスト |
| `alb_security_group_id` | string | - | ALB用セキュリティグループID |

### SSL/TLS設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `certificate_arn` | string | - | プライマリSSL証明書ARN |
| `additional_certificate_arns` | list(string) | `[]` | 追加SSL証明書ARNリスト |
| `ssl_policy` | string | `ELBSecurityPolicy-TLS-1-2-2017-01` | SSLポリシー |

### ターゲットグループ設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `target_port` | number | `80` | ターゲットポート |
| `target_protocol` | string | `HTTP` | ターゲットプロトコル |
| `target_type` | string | `ip` | ターゲットタイプ（ip/instance） |
| `health_check_enabled` | bool | `true` | ヘルスチェック有効化 |
| `health_check_path` | string | `/` | ヘルスチェックパス |
| `health_check_interval` | number | `30` | ヘルスチェック間隔（秒） |
| `health_check_timeout` | number | `5` | ヘルスチェックタイムアウト（秒） |
| `healthy_threshold` | number | `2` | 正常判定しきい値 |
| `unhealthy_threshold` | number | `2` | 異常判定しきい値 |
| `matcher` | string | `200` | 正常レスポンスコード |

### NLB設定（Staging環境）
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `create_nlb` | bool | `false` | NLB作成フラグ |
| `nlb_name` | string | - | NLBの名前 |
| `elastic_ip_allocation_ids` | list(string) | `[]` | Elastic IP割り当てIDリスト |

## 出力値

| 出力名 | 説明 |
|--------|------|
| `alb_arn` | ALBのARN |
| `alb_dns_name` | ALBのDNS名 |
| `alb_zone_id` | ALBのホストゾーンID |
| `target_group_arns` | ターゲットグループARNマップ |
| `target_group_names` | ターゲットグループ名マップ |
| `http_listener_arn` | HTTPリスナーARN |
| `https_listener_arn` | HTTPSリスナーARN |
| `nlb_arn` | NLBのARN（Staging環境） |
| `nlb_dns_name` | NLBのDNS名（Staging環境） |
| `elastic_ip_ids` | Elastic IP IDリスト |

## セキュリティ機能

### SSL/TLS設定
```hcl
# 推奨SSLポリシー
ssl_policy = "ELBSecurityPolicy-TLS-1-2-Ext-2018-06"

# 複数証明書のSNI対応
listener_certificates = [
  {
    certificate_arn = "arn:aws:acm:xxx:certificate/main"
  },
  {
    certificate_arn = "arn:aws:acm:xxx:certificate/wildcard"
  }
]
```

### セキュリティグループ設定
```hcl
resource "aws_security_group" "alb" {
  name   = "${var.environment}-alb-sg"
  vpc_id = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP from Internet"
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTPS from Internet"
  }

  egress {
    from_port       = 0
    to_port         = 0
    protocol        = "-1"
    cidr_blocks     = ["0.0.0.0/0"]
    description     = "Allow all outbound"
  }
}
```

### WAF統合
```hcl
# WAF ACL関連付け（DDoS対策）
resource "aws_wafv2_web_acl_association" "alb" {
  resource_arn = aws_lb.main.arn
  web_acl_arn  = aws_wafv2_web_acl.main.arn
}
```

## パフォーマンス最適化

### Connection Draining
```hcl
# グレースフルなシャットダウン
deregistration_delay = 300  # 5分間の接続ドレイニング
```

### スティッキーセッション
```hcl
# アプリケーションCookieベース
stickiness {
  enabled         = true
  type            = "app_cookie"
  cookie_name     = "PHPSESSID"
  cookie_duration = 86400
}
```

### クロスゾーン負荷分散
```hcl
# AZ間の均等な負荷分散
enable_cross_zone_load_balancing = true
```

## 監視・ログ

### アクセスログ
```hcl
# S3へのアクセスログ保存
access_logs {
  enabled = true
  bucket  = "alb-logs-bucket"
  prefix  = "alb-logs"
}
```

### CloudWatchメトリクス
```bash
# アクティブ接続数の確認
aws cloudwatch get-metric-statistics \
  --namespace AWS/ApplicationELB \
  --metric-name ActiveConnectionCount \
  --dimensions Name=LoadBalancer,Value=app/alb-name/xxx \
  --start-time 2024-09-17T00:00:00Z \
  --end-time 2024-09-17T23:59:59Z \
  --period 300 \
  --statistics Sum

# ターゲットレスポンスタイム
aws cloudwatch get-metric-statistics \
  --namespace AWS/ApplicationELB \
  --metric-name TargetResponseTime \
  --dimensions Name=LoadBalancer,Value=app/alb-name/xxx \
  --period 300 \
  --statistics Average
```

### アラーム設定
```hcl
# 異常なターゲット数のアラーム
resource "aws_cloudwatch_metric_alarm" "unhealthy_targets" {
  alarm_name          = "${var.environment}-alb-unhealthy-targets"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name        = "UnHealthyHostCount"
  namespace          = "AWS/ApplicationELB"
  period             = "60"
  statistic          = "Average"
  threshold          = "0"
  alarm_description  = "This metric monitors unhealthy ALB targets"
}
```

## 料金見積もり

### ALB料金（東京リージョン）

#### Production環境
| 項目 | 単価 | 使用量 | 月額料金 |
|------|------|--------|----------|
| ALB時間料金 | $0.0243/時間 | 730時間 | 約2,000円 |
| LCU料金 | $0.008/LCU時間 | 平均10 LCU | 約700円 |
| **合計** | | | **約2,700円** |

#### Staging環境
| 項目 | 単価 | 使用量 | 月額料金 |
|------|------|--------|----------|
| ALB時間料金 | $0.0243/時間 | 730時間 | 約2,000円 |
| LCU料金 | $0.008/LCU時間 | 平均2 LCU | 約150円 |
| NLB時間料金 | $0.0243/時間 | 730時間 | 約2,000円 |
| **合計** | | | **約4,150円** |

### LCU（Load Balancer Capacity Unit）計算
- 新規接続数: 25接続/秒 = 1 LCU
- アクティブ接続数: 3,000接続 = 1 LCU
- 処理バイト数: 1GB/時間 = 1 LCU
- ルール評価: 1,000ルール/秒 = 1 LCU

## トラブルシューティング

### 504 Gateway Timeout
1. ターゲットのレスポンス時間確認
2. ALBのタイムアウト設定確認（idle_timeout）
3. ターゲットグループのヘルスチェック状態確認
4. バックエンドアプリケーションのパフォーマンス確認

### 502 Bad Gateway
1. ターゲットグループの正常なターゲット数確認
2. セキュリティグループの設定確認
3. ターゲットのヘルスチェックログ確認
4. ECSタスクの起動状態確認

### SSL証明書エラー
```bash
# 証明書の確認
aws acm describe-certificate \
  --certificate-arn arn:aws:acm:xxx:certificate/xxx

# リスナーの証明書確認
aws elbv2 describe-listener-certificates \
  --listener-arn arn:aws:elasticloadbalancing:xxx
```

## 高可用性設計

### Multi-AZ配置
- 最低2つのAZにALBを配置
- 各AZに最低1つの正常なターゲット
- クロスゾーン負荷分散の有効化

### ヘルスチェック最適化
```hcl
# 適切なヘルスチェック設定
health_check {
  enabled             = true
  healthy_threshold   = 2    # 2回成功で正常
  unhealthy_threshold = 3    # 3回失敗で異常
  timeout            = 5     # 5秒でタイムアウト
  interval           = 30    # 30秒間隔
  path               = "/health"
  matcher            = "200-299"
}
```

## ベストプラクティス

1. **セキュリティ**
   - 最新のSSL/TLSポリシー使用
   - WAFとの統合によるDDoS対策
   - セキュリティグループの最小権限設定

2. **パフォーマンス**
   - 適切なアイドルタイムアウト設定
   - Connection Drainingの活用
   - ターゲットグループごとの最適化

3. **コスト最適化**
   - 不要な時間帯のALB削除（開発環境）
   - 適切なLCUサイジング
   - アクセスログの定期的なクリーンアップ

## 関連リソース

- [AWS ALB Documentation](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/)
- [ALB Pricing](https://aws.amazon.com/elasticloadbalancing/pricing/)
- [SSL/TLS Policies](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/create-https-listener.html)
- [Terraform AWS Provider - ALB](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - マルチアプリケーション対応 |