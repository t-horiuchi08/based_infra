# output "route53_admin_record_name" {
#   value = aws_route53_record.admin_record.name
# }
# output "route53_customer_record_name" {
#   value = aws_route53_record.customer_record.name
# }
# output "route53_admin_record_fqdn" {
#   value = aws_route53_record.admin_record.fqdn
# }
# output "route53_customer_record_fqdn" {
#   value = aws_route53_record.customer_record.fqdn
# }

output "t-sample-domain-ns" {
  value = aws_route53_zone.t_sample_zone.name_servers
}

output "t_sample_zone_id" {
  value = aws_route53_zone.t_sample_zone.zone_id
}

output "t_pocket_zone_id" {
  description = "t-pocket用ゾーンID"
  value = local.t_pocket_zone_id
}