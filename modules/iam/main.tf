// KMSキーのARNを取得
data "aws_secretsmanager_secret" "rds_credentials" {
  name = var.environment == "staging" ? "${var.environment}-rds-credentials" : "${var.environment}-rds-credentials-v2"
}

data "aws_secretsmanager_secret_version" "rds_credentials_version" {
  secret_id = data.aws_secretsmanager_secret.rds_credentials.id
}

data "aws_secretsmanager_secret" "google_client_credential" {
  name = var.environment == "staging" ? "${var.environment}-google-client-credential" : "${var.environment}-google-client-credential-v2"
}

data "aws_secretsmanager_secret_version" "google_client_credential_version" {
  secret_id = data.aws_secretsmanager_secret.google_client_credential.id
}

data "aws_secretsmanager_secret" "dmk_api_credential" {
  name = var.environment == "staging" ? "${var.environment}-dmk-api-credential" : "${var.environment}-dmk-api-credential-v2"
}

data "aws_secretsmanager_secret_version" "dmk_api_credential_version" {
  secret_id = data.aws_secretsmanager_secret.dmk_api_credential.id
}

// ECSのタスク実行用IAMロール
resource "aws_iam_role" "ecs_task_execution_role" {
  name = "${var.environment}-${var.ecs_task_execution_name}-role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "ecs-tasks.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
  tags = {
    Name = "${var.environment}-${var.ecs_task_execution_name}-role"
  }
}

// ECSのタスク用IAMロール
resource "aws_iam_role" "ecs_task_role" {
  name = "${var.environment}-${var.ecs_task_name}-role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
        "Principal": {
        "Service": "ecs-tasks.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
  tags = {
    Name = "${var.environment}-${var.ecs_task_name}-role"
  }
}

resource "aws_iam_policy" "kms_decrypt_policy" {
  name = "${var.environment}-${var.kms_decrypt_policy_name}-policy"
  policy = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
      {
        "Effect": "Allow",
        "Action": [
          "kms:Decrypt",
          "kms:DescribeKey"
        ],
        "Resource": data.aws_secretsmanager_secret.rds_credentials.kms_key_id
      }
    ]
  })
  tags = {
    Name = "${var.environment}-kms-decrypt-policy"
  }
}

// タスクロール用のポリシー
resource "aws_iam_policy" "ecs_task_policy" {
  name = "${var.environment}-ecs-task-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "rds:*",
          "s3:*",
          "ssm:GetParameters",
          "ssm:GetParameter",
          "ssm:GetParametersByPath",
          "ssm:UpdateInstanceInformation",
          "ssmmessages:CreateControlChannel",
          "ssmmessages:CreateDataChannel",
          "ssmmessages:OpenControlChannel",
          "ssmmessages:OpenDataChannel",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:CreateLogGroup",
          "ecs:DescribeTasks",
          "ssm:StartSession"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Name = "${var.environment}-ecs-task-policy"
  }
}

resource "aws_iam_policy" "ses_send_email_policy" {
  name = "${var.environment}-ses-send-email-policy"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "ses:SendEmail",
          "ses:SendRawEmail"
        ],
        "Resource": "arn:aws:ses:ap-northeast-1:115903059997:identity/t-sample.com",
        "Condition": {
          "StringLike": {
            "ses:FromAddress": "*@t-sample.com"
          }
        }
      }
    ]
  })

  tags = {
    Name = "${var.environment}-ses-send-email-policy"
  }
}

// タスクロールにポリシーをアタッチ
resource "aws_iam_role_policy_attachment" "ecs_task_role_policy_attachment" {
  role       = aws_iam_role.ecs_task_role.name
  policy_arn = aws_iam_policy.ecs_task_policy.arn
}

// タスクロールにSESのポリシーをアタッチ
resource "aws_iam_role_policy_attachment" "ecs_task_role_ses_policy_attachment" {
  role       = aws_iam_role.ecs_task_role.name
  policy_arn = aws_iam_policy.ses_send_email_policy.arn
}

// タスク実行ロールにポリシーをアタッチ
resource "aws_iam_role_policy_attachment" "ecr_readonly_policy" {
  role = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

// タスク実行ロールにKMSのポリシーをアタッチ
resource "aws_iam_role_policy_attachment" "ecs_task_execution_role_kms_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = aws_iam_policy.kms_decrypt_policy.arn
}

resource "aws_iam_policy" "ecs_task_execution_policy" {
  name = "${var.environment}-${var.ecs_task_execution_name}-policy"
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetAuthorizationToken",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:CreateLogGroup",
          "ssm:GetParameters",
          "ssm:GetParameter",
          "ssm:GetParametersByPath",
          "ecs:ExecuteCommand",
          "ssm:StartSession"
        ],
        Resource = "*"
      }
    ]
  })
  tags = {
    Name = "${var.environment}-${var.ecs_task_execution_name}-policy"
  }
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_role_additional_policy" {
  policy_arn = aws_iam_policy.ecs_task_execution_policy.arn
  role = aws_iam_role.ecs_task_execution_role.name
}

// Secrets Managerへのアクセスを許可するIAMポリシー
resource "aws_iam_policy" "secretsmanager_get_policy" {
  name = "${var.environment}-secretsmanager-get-policy"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = "secretsmanager:GetSecretValue",
        Resource = [
          data.aws_secretsmanager_secret.rds_credentials.arn, // RDSのシークレット
          data.aws_secretsmanager_secret.google_client_credential.arn, // Googleクライアントシークレット
          data.aws_secretsmanager_secret.dmk_api_credential.arn, // DMK APIのシークレット
          var.redis_auth_token_secret_arn // Redis認証トークンのシークレット
        ]
      }
    ]
  })

  tags = {
    Name = "${var.environment}-secretsmanager-get-policy"
  }
}

// タスク実行ロールにSecrets Managerアクセスのポリシーをアタッチ
resource "aws_iam_role_policy_attachment" "ecs_task_execution_role_secrets_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = aws_iam_policy.secretsmanager_get_policy.arn
}

resource "aws_iam_role" "eventbridge_role" {
  name = "${var.environment}-eventbridge-ecs-role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "events.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
  tags = {
    Name = "${var.environment}-eventbridge-ecs-role"
  }
}

resource "aws_iam_policy" "eventbridge_ecs_invoke_policy" {
  name = "${var.environment}-eventbridge-ecs-invoke-policy"
  policy = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
      {
        "Effect": "Allow",
        "Action": [
          "ecs:RunTask",
          "ecs:StopTask",
          "ecs:DescribeTasks",
          "iam:PassRole"
        ],
        "Resource": "*"
      },
      {
        "Effect": "Allow",
        "Action": [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:GetAuthorizationToken"
        ],
        "Resource": "*"
      }
    ]
  })
  tags = {
      Name = "${var.environment}-eventbridge-ecs-invoke-policy"
  }
}


# EventBridgeがECSタスクを実行するためのポリシーをアタッチ
resource "aws_iam_role_policy_attachment" "eventbridge_ecs_policy" {
  role       = aws_iam_role.eventbridge_role.name
  policy_arn = aws_iam_policy.eventbridge_ecs_invoke_policy.arn
}

resource "aws_iam_policy" "s3_access_policy" {
  name = "${var.environment}-s3-batch-access-policy"

  policy = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
      {
        "Effect": "Allow",
        "Action": [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ],
        "Resource": [
          "arn:aws:s3:::${var.environment}-batch",
          "arn:aws:s3:::${var.environment}-batch/*"
        ]
      }
    ]
  })
  tags = {
    Name = "${var.environment}-s3-batch-access-policy"
  }
}

// t-hp用のs3のポリシー
resource "aws_iam_policy" "t_hp_s3_access_policy" {
  name = "${var.environment}-t-hp-s3-access-policy"
  policy = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
      {
        "Effect": "Allow",
        "Action": [
          "s3:PutObject",
          "s3:GetObjectAcl",
          "s3:GetObject",
          "s3:ListBucket",
          "s3:DeleteObject",
          "s3:AbortMultipartUpload",
          "s3:ListMultipartUploadParts"
        ],
        "Resource": [
          "arn:aws:s3:::${var.environment}-t-hp-static",
          "arn:aws:s3:::${var.environment}-t-hp-static/*"
        ]
      }
    ]
  })
}

// タスクロールにbatchs3のポリシーをアタッチ
resource "aws_iam_role_policy_attachment" "ecs_task_role_s3_batch_policy_attachment" {
  role       = aws_iam_role.ecs_task_role.name
  policy_arn = aws_iam_policy.s3_access_policy.arn
}

// SQSアクセス権限のIAMポリシー
resource "aws_iam_policy" "sqs_access_policy" {
  name        = "${var.environment}-sqs-access-policy"
  description = "Policy for accessing SQS queues"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "sqs:SendMessage",
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes",
          "sqs:GetQueueUrl",
          "sqs:ChangeMessageVisibility",
          "sqs:ListQueues",
          "sqs:ListQueueTags"
        ],
        Resource = "*"
      }
    ]
  })

  tags = {
    Name = "${var.environment}-sqs-access-policy"
  }
}

// ECSタスク実行ロールにSQSアクセス権限をアタッチ
resource "aws_iam_role_policy_attachment" "ecs_task_execution_sqs_policy_attachment" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = aws_iam_policy.sqs_access_policy.arn
}

// ECSタスクロールにもSQSアクセス権限をアタッチ（キューワーカー用）
resource "aws_iam_role_policy_attachment" "ecs_task_sqs_policy_attachment" {
  role       = aws_iam_role.ecs_task_role.name
  policy_arn = aws_iam_policy.sqs_access_policy.arn
}

// ECSタスクロールにt-hp用のs3のポリシーをアタッチ
resource "aws_iam_role_policy_attachment" "ecs_task_role_t_hp_s3_policy_attachment" {
  role       = aws_iam_role.ecs_task_role.name
  policy_arn = aws_iam_policy.t_hp_s3_access_policy.arn
}