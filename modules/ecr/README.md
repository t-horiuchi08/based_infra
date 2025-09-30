# ECR Module

このモジュールは、AWS Elastic Container Registry (ECR) リポジトリを作成・管理するためのTerraformモジュールです。
コンテナイメージの安全な保存・管理を行い、ECSや他のコンテナサービスからの効率的なイメージ取得を提供します。

## 機能

- ECRプライベートリポジトリの作成・管理
- イメージスキャニング（脆弱性検出）
- ライフサイクルポリシーによる自動クリーンアップ
- イメージの暗号化
- リポジトリポリシーによるアクセス制御
- 複数アプリケーション用リポジトリ管理

## アーキテクチャ

### ECRリポジトリ構成
```
┌──────────────────────────────────────────────────────────────────┐
│                      ECR Registry Structure                      │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │                  Application Repositories                  │  │
│  │                                                            │  │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │  │
│  │  │   main-app   │  │   t-pocket   │  │     t-hp     │      │  │
│  │  │              │  │              │  │              │      │  │
│  │  │ • PHP Image  │  │ • PHP Image  │  │ • Admin App  │      │  │
│  │  │ • Nginx      │  │ • Nginx      │  │ • Front App  │      │  │
│  │  │              │  │              │  │              │      │  │
│  │  │ Tags:        │  │ Tags:        │  │ Tags:        │      │  │
│  │  │ • latest     │  │ • latest     │  │ • latest     │      │  │
│  │  │ • v1.2.3     │  │ • v1.0.1     │  │ • v2.1.0     │      │  │
│  │  │ • staging    │  │ • staging    │  │ • staging    │      │  │
│  │  └──────────────┘  └──────────────┘  └──────────────┘      │  │
│  └────────────────────────────────────────────────────────────┘  │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │                   Infrastructure Repositories              │  │
│  │                                                            │  │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │  │
│  │  │    nginx     │  │   batch      │  │   worker     │      │  │
│  │  │              │  │              │  │              │      │  │
│  │  │ • Base Image │  │ • Cron Jobs  │  │ • Queue      │      │  │
│  │  │ • Custom     │  │ • Data Proc  │  │   Worker     │      │  │
│  │  │   Config     │  │              │  │              │      │  │
│  │  └──────────────┘  └──────────────┘  └──────────────┘      │  │
│  └────────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────┘
```

### CI/CDフロー
```
┌─────────────────────────────────────────────────────────────────┐
│                      CI/CD Integration Flow                     │
│                                                                 │
│  Developer Workflow:                                            │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │  1. Code Push to Git                                    │    │
│  │  2. GitHub Actions / GitLab CI                          │    │
│  │  3. Docker Build                                        │    │
│  │  4. ECR Login                                           │    │
│  │  5. Docker Push to ECR                                  │    │
│  │  6. ECS Service Update                                  │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                 │
│  Image Flow:                                                    │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │                                                         │    │
│  │  Git Repository                                         │    │
│  │       │                                                 │    │
│  │       ▼                                                 │    │
│  │  Build Environment                                      │    │
│  │       │                                                 │    │
│  │       ▼                                                 │    │
│  │  ┌─────────────────────────────────────────────────┐    │    │
│  │  │              ECR Repository                     │    │    │
│  │  │                                                 │    │    │
│  │  │  • Vulnerability Scanning                       │    │    │
│  │  │  • Image Signing                                │    │    │
│  │  │  • Lifecycle Management                         │    │    │
│  │  └─────────────────────────────────────────────────┘    │    │
│  │       │                                                 │    │
│  │       ▼                                                 │    │
│  │  ECS Service Deployment                                 │    │
│  └─────────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────┘
```

## 使用方法

### 基本的な使用例

#### アプリケーション用リポジトリ
```hcl
module "ecr" {
  source = "../../modules/ecr"

  environment = "production"
  
  # アプリケーション用リポジトリ
  repositories = {
    main_app = {
      name                 = "main-app"
      image_tag_mutability = "MUTABLE"
      
      # 脆弱性スキャニング
      scan_on_push = true
      
      # ライフサイクルポリシー
      lifecycle_policy = {
        untagged_expire_days = 7
        tagged_keep_count    = 10
        production_keep_count = 50
      }
    }
    
    nginx = {
      name                 = "nginx"
      image_tag_mutability = "MUTABLE"
      scan_on_push         = true
      
      lifecycle_policy = {
        untagged_expire_days = 3
        tagged_keep_count    = 5
      }
    }
    
    t_pocket = {
      name                 = "t-pocket"
      image_tag_mutability = "MUTABLE"
      scan_on_push         = true
    }
  }
  
  # 共通設定
  enable_encryption = true
  kms_key_id       = "alias/ecr-encryption-key"
}
```

#### 開発環境用設定
```hcl
module "ecr" {
  source = "../../modules/ecr"

  environment = "staging"
  
  repositories = {
    main_app_staging = {
      name                 = "main-app"
      image_tag_mutability = "MUTABLE"
      scan_on_push         = false  # 開発環境ではスキャン無効
      
      # 短いライフサイクル
      lifecycle_policy = {
        untagged_expire_days = 1
        tagged_keep_count    = 3
      }
    }
  }
  
  # 開発者アクセス許可
  allow_cross_account_access = false
  developer_access_enabled   = true
}
```

## 入力変数

### 基本設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `environment` | string | - | 環境名（staging, production） |
| `aws_account_id` | string | - | AWSアカウントID |
| `aws_region` | string | `ap-northeast-1` | AWSリージョン |

### リポジトリ設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `repositories` | map(object) | `{}` | リポジトリ設定マップ |
| `repository_prefix` | string | `""` | リポジトリ名プレフィックス |
| `default_image_tag_mutability` | string | `MUTABLE` | デフォルトタグ変更可能性 |

### セキュリティ設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `enable_encryption` | bool | `true` | 暗号化有効化 |
| `kms_key_id` | string | `""` | KMS暗号化キーID |
| `enable_scan_on_push` | bool | `true` | プッシュ時脆弱性スキャン |
| `enable_image_scanning` | bool | `true` | イメージスキャニング有効化 |

### ライフサイクル設定
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `default_untagged_expire_days` | number | `7` | タグなしイメージ削除日数 |
| `default_tagged_keep_count` | number | `10` | タグ付きイメージ保持数 |
| `enable_lifecycle_policy` | bool | `true` | ライフサイクルポリシー有効化 |

### アクセス制御
| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `allow_cross_account_access` | bool | `false` | クロスアカウントアクセス許可 |
| `trusted_accounts` | list(string) | `[]` | 信頼するアカウントIDリスト |
| `ecs_service_arns` | list(string) | `[]` | アクセス許可ECSサービスARN |

## 出力値

| 出力名 | 説明 |
|--------|------|
| `repository_urls` | リポジトリURLマップ |
| `repository_arns` | リポジトリARNマップ |
| `repository_names` | リポジトリ名リスト |
| `registry_id` | ECRレジストリID |

## セキュリティ機能

### イメージスキャニング
```hcl
# CVE脆弱性データベースによるスキャン
resource "aws_ecr_repository" "main" {
  name                 = var.repository_name
  image_tag_mutability = "MUTABLE"
  
  image_scanning_configuration {
    scan_on_push = true
  }
  
  encryption_configuration {
    encryption_type = "KMS"
    kms_key        = var.kms_key_id
  }
}
```

### アクセス制御ポリシー
```hcl
# ECSタスクのみアクセス許可
data "aws_iam_policy_document" "ecr_policy" {
  statement {
    effect = "Allow"
    
    principals {
      type        = "AWS"
      identifiers = [
        "arn:aws:iam::${var.aws_account_id}:role/ecs-task-execution-role"
      ]
    }
    
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage"
    ]
  }
  
  # CI/CDパイプライン用権限
  statement {
    effect = "Allow"
    
    principals {
      type        = "AWS"
      identifiers = [
        "arn:aws:iam::${var.aws_account_id}:role/github-actions-role"
      ]
    }
    
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
      "ecr:PutImage",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload"
    ]
  }
}
```

### イメージ署名
```bash
# Docker Content Trust による署名
export DOCKER_CONTENT_TRUST=1
docker push 123456789.dkr.ecr.ap-northeast-1.amazonaws.com/app:latest
```

## ライフサイクル管理

### 基本ライフサイクルポリシー
```json
{
  "rules": [
    {
      "rulePriority": 1,
      "description": "Delete untagged images older than 7 days",
      "selection": {
        "tagStatus": "untagged",
        "countType": "sinceImagePushed",
        "countUnit": "days",
        "countNumber": 7
      },
      "action": {
        "type": "expire"
      }
    },
    {
      "rulePriority": 2,
      "description": "Keep only 10 tagged images",
      "selection": {
        "tagStatus": "tagged",
        "countType": "imageCountMoreThan",
        "countNumber": 10
      },
      "action": {
        "type": "expire"
      }
    }
  ]
}
```

### 環境別ライフサイクル
```hcl
# Production環境: 長期保持
lifecycle_policy_production = jsonencode({
  rules = [
    {
      rulePriority = 1
      description  = "Keep production images for 90 days"
      selection = {
        tagStatus     = "tagged"
        tagPrefixList = ["prod", "release"]
        countType     = "sinceImagePushed"
        countUnit     = "days"
        countNumber   = 90
      }
      action = {
        type = "expire"
      }
    }
  ]
})

# Staging環境: 短期保持
lifecycle_policy_staging = jsonencode({
  rules = [
    {
      rulePriority = 1
      description  = "Keep staging images for 7 days"
      selection = {
        tagStatus   = "any"
        countType   = "sinceImagePushed"
        countUnit   = "days"
        countNumber = 7
      }
      action = {
        type = "expire"
      }
    }
  ]
})
```

## CI/CD連携

### GitHub Actions例
```yaml
name: Build and Push to ECR

on:
  push:
    branches: [main, develop]

jobs:
  build:
    runs-on: ubuntu-latest
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v3
      
    - name: Configure AWS credentials
      uses: aws-actions/configure-aws-credentials@v2
      with:
        aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
        aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
        aws-region: ap-northeast-1
        
    - name: Login to Amazon ECR
      id: login-ecr
      uses: aws-actions/amazon-ecr-login@v1
      
    - name: Build and push image
      env:
        ECR_REGISTRY: ${{ steps.login-ecr.outputs.registry }}
        ECR_REPOSITORY: main-app
        IMAGE_TAG: ${{ github.sha }}
      run: |
        docker build -t $ECR_REGISTRY/$ECR_REPOSITORY:$IMAGE_TAG .
        docker push $ECR_REGISTRY/$ECR_REPOSITORY:$IMAGE_TAG
        
        # latest タグも付与
        docker tag $ECR_REGISTRY/$ECR_REPOSITORY:$IMAGE_TAG $ECR_REGISTRY/$ECR_REPOSITORY:latest
        docker push $ECR_REGISTRY/$ECR_REPOSITORY:latest
```

### イメージスキャン結果の確認
```bash
# スキャン結果の取得
aws ecr describe-image-scan-findings \
  --repository-name main-app \
  --image-id imageTag=latest \
  --query 'imageScanFindings.findings[?severity==`HIGH`]'
```

## 監視・アラート

### CloudWatchメトリクス
```bash
# リポジトリサイズの確認
aws cloudwatch get-metric-statistics \
  --namespace AWS/ECR \
  --metric-name RepositorySizeInBytes \
  --dimensions Name=RepositoryName,Value=main-app \
  --start-time 2024-09-01T00:00:00Z \
  --end-time 2024-09-17T00:00:00Z \
  --period 86400 \
  --statistics Maximum
```

### 脆弱性アラート
```hcl
# 高リスク脆弱性発見時のアラート
resource "aws_cloudwatch_event_rule" "ecr_scan_complete" {
  name        = "ecr-scan-complete"
  description = "Capture ECR scan completion"
  
  event_pattern = jsonencode({
    source      = ["aws.ecr"]
    detail-type = ["ECR Image Scan"]
    detail = {
      scan-status = ["COMPLETE"]
      finding-counts = {
        HIGH = [{
          "numeric": [">", 0]
        }]
      }
    }
  })
}
```

## コスト最適化

### ストレージ料金
| 項目 | 料金（東京リージョン） | 説明 |
|------|-------------------|------|
| ストレージ料金 | $0.10/GB/月 | イメージ保存料金 |
| データ転送（OUT） | $0.114/GB | インターネットへの転送 |
| データ転送（IN） | 無料 | アップロード |

### コスト削減戦略
```hcl
# 1. マルチステージビルドでイメージサイズ削減
# Dockerfile例
FROM node:16 AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production

FROM node:16-alpine
WORKDIR /app
COPY --from=builder /app/node_modules ./node_modules
COPY . .
EXPOSE 3000
CMD ["node", "server.js"]

# 2. 効率的なライフサイクルポリシー
lifecycle_policy = {
  # 開発環境では短期保持
  development_expire_days = 3
  # 本番環境では必要最小限保持
  production_keep_count = 20
}
```

## トラブルシューティング

### プッシュエラー
```bash
# 認証エラーの解決
aws ecr get-login-password --region ap-northeast-1 | \
  docker login --username AWS --password-stdin \
  123456789.dkr.ecr.ap-northeast-1.amazonaws.com

# タグの確認
aws ecr list-images --repository-name main-app

# リポジトリポリシーの確認
aws ecr get-repository-policy --repository-name main-app
```

### 脆弱性スキャンエラー
```bash
# スキャン状態の確認
aws ecr describe-image-scan-findings \
  --repository-name main-app \
  --image-id imageTag=latest \
  --query 'imageScanStatus'

# 手動スキャンの実行
aws ecr start-image-scan \
  --repository-name main-app \
  --image-id imageTag=latest
```

## ベストプラクティス

1. **イメージタグ戦略**
   - セマンティックバージョニング使用
   - 環境別タグ（staging, production）
   - Git コミットハッシュの活用

2. **セキュリティ**
   - 定期的な脆弱性スキャン実行
   - 最小権限の原則でアクセス制御
   - イメージ署名の実装

3. **運用効率化**
   - ライフサイクルポリシーの適切な設定
   - CI/CDパイプラインとの統合
   - 監視・アラートの設定

## 関連リソース

- [AWS ECR Documentation](https://docs.aws.amazon.com/ecr/)
- [ECR Image Scanning](https://docs.aws.amazon.com/AmazonECR/latest/userguide/image-scanning.html)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [Terraform AWS Provider - ECR](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecr_repository)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - マルチアプリケーション対応 |