output "user_pool_id" {
  description = "CognitoユーザープールのID"
  value       = aws_cognito_user_pool.main.id
}

output "user_pool_arn" {
  description = "CognitoユーザープールのARN"
  value       = aws_cognito_user_pool.main.arn
}

output "user_pool_client_id" {
  description = "Cognitoアプリクライアントのクライアントid"
  value       = aws_cognito_user_pool_client.client.id
}

output "user_pool_client_secret" {
  description = "Cognitoアプリクライアントのシークレット"
  value       = aws_cognito_user_pool_client.client.client_secret
  sensitive   = true
}

output "user_pool_domain" {
  description = "Cognitoユーザープールのドメイン"
  value       = "https://${aws_cognito_user_pool_domain.main.domain}.auth.${var.region}.amazoncognito.com"
}

output "hosted_ui_url" {
  description = "CognitoホストされたUIのURL"
  value       = "https://${aws_cognito_user_pool_domain.main.domain}.auth.${var.region}.amazoncognito.com/login?client_id=${aws_cognito_user_pool_client.client.id}&response_type=code&scope=email+openid+profile&redirect_uri=${var.callback_urls[0]}"
}
