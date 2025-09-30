# AWS Infrastructure Management with Terraform

## 目次
1. [tfenvのインストールと設定](#tfenvのインストールと設定)
2. [Terraform Cloudとの連携](#terraform-cloudとの連携)
3. [ECRタグの確認とTerraform実行](#ecrタグの確認とterraform実行)
4. [GitHub Actionsワークフローの仕様](#github-actionsワークフローの仕様)
5. [Terraformのcount使用時の注意点](#terraformのcount使用時の注意点)

## tfenvのインストールと設定

### macOSでのインストール
```bash
# Homebrewを使用したインストール
brew install tfenv

# インストール確認
tfenv --version
```

### Linuxでのインストール
```bash
# GitHubからクローン
git clone https://github.com/tfutils/tfenv.git ~/.tfenv

# パスを通す（.bashrcまたは.zshrcに追加）
echo 'export PATH="$HOME/.tfenv/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

### 特定バージョンのTerraformをインストール
```bash
# 利用可能なバージョンを確認
tfenv list-remote

# バージョン1.9.3をインストール（このプロジェクトで使用）
tfenv install 1.9.3

# インストール済みバージョンを確認
tfenv list

# 使用するバージョンを設定
tfenv use 1.9.3

# バージョン確認
terraform version
```

### プロジェクト固有のバージョン設定
```bash
# プロジェクトディレクトリに.terraform-versionファイルを作成
echo "1.9.3" > .terraform-version
```

## Terraform Cloudとの連携

### 1. Terraform Cloudアカウントの作成
1. [Terraform Cloud](https://app.terraform.io/signup/account)にアクセス
2. アカウントを作成またはログイン

### 2. APIトークンの発行
```bash
# terraform loginコマンドを実行
terraform login

# ブラウザが自動で開きます
# 開かない場合は、表示されるURLにアクセス
```

#### 手動でのトークン発行手順
1. Terraform Cloudにログイン
2. User Settings → Tokens に移動
3. 「Create an API token」をクリック
4. トークンに名前を付けて生成
5. 生成されたトークンをコピー（一度しか表示されません）

### 3. ローカルへのトークン設定
```bash
# terraform loginで自動設定される場合
# ~/.terraform.d/credentials.tfrc.json に保存される

# 手動で設定する場合
cat > ~/.terraform.d/credentials.tfrc.json <<EOF
{
  "credentials": {
    "app.terraform.io": {
      "token": "YOUR_API_TOKEN_HERE"
    }
  }
}
EOF

# ファイルの権限を設定
chmod 600 ~/.terraform.d/credentials.tfrc.json
```

## ECRタグの確認とTerraform実行

### 1. AWSコンソールでECRタグを確認

#### ECRリポジトリと対応する変数
- `staging-t-sample-app-php` → `image_tag`
- `staging-t-pocket-php` → `t_pocket_image_tag`
- `staging-hp-app-php` → `t_hp_image_tag`

#### 確認手順
1. AWSコンソールにログイン
2. ECR（Elastic Container Registry）サービスに移動
3. 各リポジトリをクリック
4. 最新のイメージタグを確認（通常はタイムスタンプやコミットハッシュ）

### 2. AWS CLIでのタグ確認（代替方法）
```bash
# AWS認証情報を設定
aws configure

# t-sampleのイメージタグを取得
aws ecr describe-images --repository-name staging-t-sample-app-php \
  --query "reverse(sort_by(imageDetails[?imageTags!=null], &imagePushedAt))[0].imageTags[0]" \
  --output text

# t-pocketのイメージタグを取得
aws ecr describe-images --repository-name staging-t-pocket-php \
  --query "reverse(sort_by(imageDetails[?imageTags!=null], &imagePushedAt))[0].imageTags[0]" \
  --output text

# t-hpのイメージタグを取得
aws ecr describe-images --repository-name staging-hp-app-php \
  --query "reverse(sort_by(imageDetails[?imageTags!=null], &imagePushedAt))[0].imageTags[0]" \
  --output text
```

### 3. Terraform実行手順

#### 環境ディレクトリへの移動
```bash
# 検証環境の場合
cd enviroments/staging

# 本番環境の場合
cd enviroments/production
```

#### Terraformの初期化
```bash
terraform init
```

#### Plan実行（変更内容の確認）
```bash
# 取得したイメージタグを変数として指定
terraform plan \
  -var "image_tag=YOUR_IMAGE_TAG" \
  -var "t_pocket_image_tag=YOUR_T_POCKET_TAG" \
  -var "t_hp_image_tag=YOUR_T_HP_TAG"

# 例：実際のタグを使用する場合
terraform plan \
  -var "image_tag=2024-01-15-123456" \
  -var "t_pocket_image_tag=2024-01-15-234567" \
  -var "t_hp_image_tag=2024-01-15-345678"
```

#### Apply実行（変更の適用）
```bash
# Planで確認した内容を適用
terraform apply \
  -var "image_tag=YOUR_IMAGE_TAG" \
  -var "t_pocket_image_tag=YOUR_T_POCKET_TAG" \
  -var "t_hp_image_tag=YOUR_T_HP_TAG"

# 自動承認する場合（CI/CDで使用）
terraform apply \
  -var "image_tag=YOUR_IMAGE_TAG" \
  -var "t_pocket_image_tag=YOUR_T_POCKET_TAG" \
  -var "t_hp_image_tag=YOUR_T_HP_TAG" \
  -auto-approve
```

## GitHub Actionsワークフローの仕様

### deploy_to_staging_updated_ecs.yamlの概要

このワークフローは、ECSサービスの更新を自動化するために設計されています。

### トリガー条件

1. **repository_dispatch**（外部トリガー）
   - `staging-update-ecs-service`: t-sampleサービスの更新
   - `staging-update-ecs-t-pocket-service`: t-pocketサービスの更新
   - `staging-update-ecs-t-hp-service`: t-hpサービスの更新

2. **workflow_dispatch**（手動トリガー）
   - `service_type`: 対象サービスの選択（t-sample/t-pocket/t-hp）
   - `plan_or_apply`: 実行モードの選択（plan/apply）

### ワークフローの処理フロー

```mermaid
graph TD
    A[ワークフロー開始] --> B{トリガータイプ}
    B -->|repository_dispatch| C[外部からの自動実行]
    B -->|workflow_dispatch| D[手動実行]
    
    C --> E[AWS認証設定]
    D --> E
    
    E --> F[ECRから最新タグ取得]
    F --> G[3つのサービスのタグを取得]
    G --> H[Terraform初期化]
    H --> I{実行モード}
    
    I -->|plan| J[terraform plan実行]
    I -->|apply| K[terraform apply実行]
    
    J --> L[Slackに結果通知]
    K --> L
    L --> M[ワークフロー終了]
```

### 主要なステップ

1. **AWS認証設定**
   - IAMロールを使用したOIDC認証
   - 一時的な認証情報の取得（1200秒有効）

2. **ECRイメージタグの取得**
   - 3つのECRリポジトリから最新のイメージタグを取得
   - 各タグはGitHub Actionsのoutputとして保存

3. **Terraform実行**
   - terraform initで初期化
   - plan/applyの選択に応じて実行
   - 3つのイメージタグを変数として渡す

4. **通知**
   - tfnotifyを使用してSlackに結果を通知
   - サービスごとに異なるSlackチャンネルに送信

### 環境変数とシークレット

- `AWS_REGION`: AWSリージョン
- `AWS_ACCOUNT_ID`: AWSアカウントID
- `AWS_ROLE_TO_ASSUME`: 使用するIAMロール
- `TF_API_TOKEN`: Terraform CloudのAPIトークン
- `SLACK_TOKEN`: Slack通知用トークン（サービスごと）
- `SLACK_CHANNEL_ID`: Slack通知先チャンネル（サービスごと）

## Terraformのcount使用時の注意点

### 1. countによる条件付きリソース作成

moduleでcountを使用して環境ごとにリソースを作成する場合の例：

```hcl
# modules/example/main.tf
resource "aws_instance" "example" {
  count = var.environment == "staging" ? 1 : 0
  
  instance_type = "t3.micro"
  # その他の設定...
}
```

### 2. リソース参照時の配列指定

**countを使用した場合、リソースは配列として扱われる**

```hcl
# 別のリソースから参照する場合
resource "aws_eip" "example" {
  # countを使用している場合は[0]でアクセス
  instance = aws_instance.example[0].id
}

# outputで参照する場合
output "instance_id" {
  # 条件付きで要素を取得
  value = length(aws_instance.example) > 0 ? aws_instance.example[0].id : null
}
```

### 3. countを削除した場合の変更

countを削除すると、リソースは単一オブジェクトになる：

```hcl
# countを削除した場合
resource "aws_instance" "example" {
  # count = var.environment == "staging" ? 1 : 0  # 削除
  
  instance_type = "t3.micro"
}

# 参照方法も変更が必要
resource "aws_eip" "example" {
  # 配列指定[0]が不要になる
  instance = aws_instance.example.id  # .example[0].id から変更
}
```

### 4. 環境固有リソースでも全環境で変数定義が必要な理由

#### 理由1: Terraformの変数検証
Terraformは、実行前に全ての変数が定義されているか検証します。countで条件分岐していても、変数の存在チェックは行われます。

#### 理由2: モジュール設計の一貫性
```hcl
# modules/example/variables.tf
variable "staging_only_config" {
  description = "検証環境専用の設定"
  type        = string
  default     = ""  # デフォルト値を設定
}

# enviroments/production/main.tf
module "example" {
  source = "../../modules/example"
  
  # 本番環境でも変数を渡す必要がある（空文字でも可）
  staging_only_config = ""  # または意味のないデフォルト値
}

# enviroments/staging/main.tf
module "example" {
  source = "../../modules/example"
  
  staging_only_config = "actual-staging-value"
}
```

#### 理由3: 将来の拡張性
環境固有の設定が後から本番環境でも必要になる可能性を考慮し、統一的なインターフェースを維持。

### ベストプラクティス

1. **環境固有の変数にはデフォルト値を設定**
```hcl
variable "staging_specific_var" {
  type    = string
  default = ""  # 本番環境では使用されないがエラーを防ぐ
}
```

2. **条件付きリソースの参照は慎重に**
```hcl
# 安全な参照方法
output "conditional_resource_id" {
  value = try(aws_instance.example[0].id, null)
}
```

3. **環境変数で制御**
```hcl
# variable.tf
variable "environment" {
  description = "実行環境"
  type        = string
  validation {
    condition     = contains(["staging", "production"], var.environment)
    error_message = "環境は staging または production である必要があります。"
  }
}
```

4. **countよりfor_eachの検討**
```hcl
# より柔軟な実装
resource "aws_instance" "example" {
  for_each = var.environment == "staging" ? { "staging" = true } : {}
  
  instance_type = "t3.micro"
}

# 参照時
output "instance_id" {
  value = try(aws_instance.example["staging"].id, null)
}
```

## トラブルシューティング

### tfenvが認識されない
```bash
# パスが通っているか確認
echo $PATH

# .bashrcまたは.zshrcにパスを追加
export PATH="$HOME/.tfenv/bin:$PATH"
```

### Terraform Cloudの認証エラー
```bash
# 認証情報をリセット
rm ~/.terraform.d/credentials.tfrc.json
terraform login
```

### ECRタグが取得できない
```bash
# AWS認証情報を確認
aws sts get-caller-identity

# 適切なロールにスイッチ
aws sts assume-role --role-arn arn:aws:iam::ACCOUNT_ID:role/ROLE_NAME --role-session-name test-session
```

## 参考リンク

- [tfenv GitHub](https://github.com/tfutils/tfenv)
- [Terraform Cloud Documentation](https://developer.hashicorp.com/terraform/cloud-docs)
- [AWS ECR Documentation](https://docs.aws.amazon.com/ecr/)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
