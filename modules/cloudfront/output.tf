output "t_hp_cloudfront_distribution_id" {
  description = "T-HP CloudFront Distribution ID"
  value       = length(aws_cloudfront_distribution.t_hp_static_distribution) > 0 ? aws_cloudfront_distribution.t_hp_static_distribution[0].id : ""
}

output "t_hp_cloudfront_distribution_arn" {
  description = "T-HP CloudFront Distribution ARN"
  value       = length(aws_cloudfront_distribution.t_hp_static_distribution) > 0 ? aws_cloudfront_distribution.t_hp_static_distribution[0].arn : ""
}

output "t_hp_cloudfront_domain_name" {
  description = "T-HP CloudFront Distribution Domain Name"
  value       = length(aws_cloudfront_distribution.t_hp_static_distribution) > 0 ? aws_cloudfront_distribution.t_hp_static_distribution[0].domain_name : ""
}

output "t_hp_cloudfront_hosted_zone_id" {
  description = "T-HP CloudFront Distribution Hosted Zone ID"
  value       = length(aws_cloudfront_distribution.t_hp_static_distribution) > 0 ? aws_cloudfront_distribution.t_hp_static_distribution[0].hosted_zone_id : ""
}
