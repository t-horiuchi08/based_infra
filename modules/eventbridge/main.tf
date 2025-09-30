resource "aws_cloudwatch_event_rule" "get_diff_stock" {
  name        = "${var.environment}-get-diff-stock"
  description = "平日8:00～18:00、1時間おき"
  schedule_expression = "cron(0 8-18 ? * 2-6 *)" # 8:00-23:00の間、15分毎に実行
}

resource "aws_cloudwatch_event_target" "ecs_task_target" {
  rule = aws_cloudwatch_event_rule.get_diff_stock.name
  arn = var.ecs_cluster_arn
  role_arn = var.eventbridge_ecs_role_arn
  ecs_target {
    task_definition_arn = var.ecs_app_task_definition_arn
    launch_type         = "FARGATE"
    network_configuration {
      subnets         = var.private_subnet_ids
      security_groups = [var.service_security_group__batch]
      assign_public_ip = false
    }
  }
  input = jsonencode({
    containerOverrides = [
      {
        name    = "${var.environment}-${var.ecs_container_name__batch_php}"
        command = [
          "php", "artisan", "inventory:fetch-diff"
        ]
      }
    ]
  })
}