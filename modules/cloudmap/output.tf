output "discovery_service_namespace_id" {
  value = aws_service_discovery_private_dns_namespace.my_namespace.id
}
output "my_t_hp_service_arn" {
  value = length(aws_service_discovery_service.my_t_hp_service) > 0 ? aws_service_discovery_service.my_t_hp_service[0].arn : ""
}
output "cloudmap_my_t_hp_app_service_arn" {
  value = length(aws_service_discovery_service.my_t_hp_service) > 0 ? aws_service_discovery_service.my_t_hp_service[0].arn : ""
}