output "sqs_queue_url" {
  value = aws_sqs_queue.app_queue.url
  description = "URL of the main application SQS queue"
}

output "sqs_dead_letter_queue_url" {
  value = aws_sqs_queue.app_dead_letter_queue.url
  description = "URL of the dead letter SQS queue"
}

output "t_pocket_sqs_queue_url" {
  value = aws_sqs_queue.t_pocket_queue.url
  description = "URL of the t-pocket application SQS queue"
}

output "t_pocket_sqs_dead_letter_queue_url" {
  value = aws_sqs_queue.t_pocket_dead_letter_queue.url
  description = "URL of the t-pocket dead letter SQS queue"
} 

output "sqs_queue_name" {
  value = aws_sqs_queue.app_queue.name
  description = "Name of the main application SQS queue"
}

output "t_pocket_sqs_queue_name" {
  value = aws_sqs_queue.t_pocket_queue.name
  description = "Name of the t-pocket application SQS queue"
}

/**
t-hp用のSQSキュー
*/
output "t_hp_admin_sqs_queue_url" {
  value = aws_sqs_queue.t_hp_admin_queue.url
  description = "URL of the t-hp admin application SQS queue"
}

output "t_hp_admin_sqs_queue_name" {
  value = aws_sqs_queue.t_hp_admin_queue.name
  description = "Name of the t-hp admin application SQS queue"
}

output "t_hp_admin_sqs_dead_letter_queue_url" {
  value = aws_sqs_queue.t_hp_admin_dead_letter_queue.url
  description = "URL of the t-hp admin dead letter SQS queue"
}
output "t_hp_admin_sqs_dead_letter_queue_name" {
  value = aws_sqs_queue.t_hp_admin_dead_letter_queue.name
  description = "Name of the t-hp admin dead letter SQS queue"
}