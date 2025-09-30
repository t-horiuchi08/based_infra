output "app_nginx_repository_url" {
  value = aws_ecr_repository.app_nginx_repo.repository_url
}

output "app_php_repository_url" {
  value = aws_ecr_repository.app_php_repo.repository_url
}

output "batch_nginx_repository_url" {
  value = aws_ecr_repository.batch_nginx_repo.repository_url
}

output "batch_php_repository_url" {
  value = aws_ecr_repository.batch_php_repo.repository_url
}

output "t_pocket_nginx_repository_url" {
  value = aws_ecr_repository.t_pocket_nginx_repo.repository_url
}

output "t_pocket_php_repository_url" {
  value = aws_ecr_repository.t_pocket_php_repo.repository_url
}

output "hp_app_php_repository_url" {
  value = aws_ecr_repository.hp_app_php_repo.repository_url
}

output "hp_app_nginx_repository_url" {
  value = aws_ecr_repository.hp_app_nginx_repo.repository_url
}