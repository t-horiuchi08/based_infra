resource "aws_sqs_queue" "app_queue" {
  name                      = "${var.environment}-app-queue"
  delay_seconds             = 0
  max_message_size          = 262144  # 256 KB
  message_retention_seconds = 345600  # 4日間
  receive_wait_time_seconds = 10      # ロングポーリング設定
  visibility_timeout_seconds = 60     # 処理中のメッセージが他のワーカーに見えなくなる時間

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.app_dead_letter_queue.arn
    maxReceiveCount     = 5  # 5回試行してもエラーになったらデッドレターキューへ
  })

  tags = {
    Name        = "${var.environment}-app-queue"
  }
}

# デッドレターキュー（処理に失敗したメッセージが送られる先）
resource "aws_sqs_queue" "app_dead_letter_queue" {
  name                      = "${var.environment}--app-dead-letter-queue"
  message_retention_seconds = 1209600  # 14日間保持
  
  tags = {
    Name        = "${var.environment}-app-dead-letter-queue"
  }
}

# t-pocket用のSQSキュー
resource "aws_sqs_queue" "t_pocket_queue" {
  name                      = "${var.environment}-t-pocket-queue"
  delay_seconds             = 0
  max_message_size          = 262144  # 256 KB
  message_retention_seconds = 345600  # 4日間
  receive_wait_time_seconds = 10      # ロングポーリング設定
  visibility_timeout_seconds = 60     # 処理中のメッセージが他のワーカーに見えなくなる時間

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.t_pocket_dead_letter_queue.arn
    maxReceiveCount     = 5  # 5回試行してもエラーになったらデッドレターキューへ
  })

  tags = {
    Name        = "${var.environment}-t-pocket-queue"
  }
}

# t-pocket用のデッドレターキュー
resource "aws_sqs_queue" "t_pocket_dead_letter_queue" {
  name                      = "${var.environment}-t-pocket-dead-letter-queue"
  message_retention_seconds = 1209600  # 14日間保持
  
  tags = {
    Name        = "${var.environment}-t-pocket-dead-letter-queue"
  }
}

/**
t-hp用のSQSキュー
*/
resource "aws_sqs_queue" "t_hp_admin_queue" {
  name                      = "${var.environment}-t-hp-admin-queue"
  delay_seconds             = 0
  max_message_size          = 262144  # 256 KB
  message_retention_seconds = 345600  # 4日間
  receive_wait_time_seconds = 10      # ロングポーリング設定

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.t_hp_admin_dead_letter_queue.arn
    maxReceiveCount     = 5  # 5回試行してもエラーになったらデッドレターキューへ
  })

  tags = {
    Name        = "${var.environment}-t-hp-admin-queue"
  }
}

resource "aws_sqs_queue" "t_hp_admin_dead_letter_queue" {
  name                      = "${var.environment}-t-hp-admin-dead-letter-queue"
  message_retention_seconds = 1209600  # 14日間保持
  
  tags = {
    Name        = "${var.environment}-t-hp-admin-dead-letter-queue"
  }
}