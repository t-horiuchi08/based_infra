output "app_name" {
  value = var.app_name
}
output "domain_name" {
  value = var.domain_name
}

output "t_sample_domain_name" {
  value = var.t_sample_domain_name
}

// クライアントへ渡すためのCNAME一覧
# output "t_hp_front_acm_dns_validation_records" {
#   value = length(aws_acm_certificate_validation.t_hp_front_cert_validation) > 0 ? {
#     for dvo in aws_acm_certificate_validation.t_hp_front_cert_validation[0].validation_record_fqdns :
#     dvo => {
#       name = dvo
#       type = "CNAME"
#       records = dvo
#     }
#   } : {}
# }
output "t_hp_front_acm_certificate_arn" {
  value = length(aws_acm_certificate.t_hp_front_cert) > 0 ? aws_acm_certificate.t_hp_front_cert[0].arn : ""
}
output "t_hp_admin_acm_certificate_arn" {
  value = length(aws_acm_certificate.t_hp_admin_cert) > 0 ? aws_acm_certificate.t_hp_admin_cert[0].arn : ""
}