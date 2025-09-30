output "cloudfront_web_acl_arn" {
  description = "CloudFront Web ACL ARN"
  value       = length(aws_wafv2_web_acl.cloudfront_web_acl) > 0 ? aws_wafv2_web_acl.cloudfront_web_acl[0].arn : ""
}

output "t_hp_admin_web_acl_arn" {
  description = "T-HP Admin Web ACL ARN"
  value       = length(aws_wafv2_web_acl.t_hp_admin_web_acl) > 0 ? aws_wafv2_web_acl.t_hp_admin_web_acl[0].arn : ""
}

output "t_hp_front_web_acl_arn" {
  description = "T-HP Front Web ACL ARN"
  value       = length(aws_wafv2_web_acl.t_hp_front_web_acl) > 0 ? aws_wafv2_web_acl.t_hp_front_web_acl[0].arn : ""
}

