output "alb_arn" {
  value = aws_alb.application_load_balancer.arn
}

output "alb_target_group_arn" {
  value = aws_alb_target_group.https_target_group.arn
}

output "alb_listener_arn" {
  value = aws_alb_listener.http_listener.arn
}

// 7/13追加
output "nlb_eip_az_a_id" {
  value = length(aws_eip.nlb_eip_az-a) > 0 ? aws_eip.nlb_eip_az-a[0].id : null
}

output "nlb_eip_az_c_id" {
  value = length(aws_eip.nlb_eip_az-c) > 0 ? aws_eip.nlb_eip_az-c[0].id : null
}

output "ecs_alb_dns_name" {
  value = aws_alb.application_load_balancer.dns_name
}

output "ecs_alb_zone_id" {
  value = aws_alb.application_load_balancer.zone_id
}

output "t_pocket_target_group_arn" {
  value = aws_alb_target_group.t_pocket_target_group.arn
}
/**
t-hp用
*/
output "t_hp_front_target_group_arn" {
  value = length(aws_alb_target_group.t_hp_front_target_group) > 0 ? aws_alb_target_group.t_hp_front_target_group[0].arn : ""
}
output "t_hp_admin_target_group_arn" {
  value = length(aws_alb_target_group.t_hp_admin_target_group) > 0 ? aws_alb_target_group.t_hp_admin_target_group[0].arn : ""
}
output "t_hp_admin_http_listener_arn" {
  value = length(aws_alb_listener.t_hp_admin_http_listener) > 0 ? aws_alb_listener.t_hp_admin_http_listener[0].arn : ""
}
output "t_hp_admin_https_listener_arn" {
  value = length(aws_alb_listener.t_hp_admin_https_listener) > 0 ? aws_alb_listener.t_hp_admin_https_listener[0].arn : ""
}
output "t_hp_front_http_listener_arn" {
  value = length(aws_alb_listener.t_hp_front_http_listener) > 0 ? aws_alb_listener.t_hp_front_http_listener[0].arn : ""
}
output "t_hp_front_https_listener_arn" {
  value = length(aws_alb_listener.t_hp_front_https_listener) > 0 ? aws_alb_listener.t_hp_front_https_listener[0].arn : ""
}

// t-hp ALB ARN outputs
output "t_hp_front_alb_arn" {
  value = length(aws_alb.t_hp_front_alb) > 0 ? aws_alb.t_hp_front_alb[0].arn : ""
}

output "t_hp_admin_alb_arn" {
  value = length(aws_alb.t_hp_admin_alb) > 0 ? aws_alb.t_hp_admin_alb[0].arn : ""
}

// t-hp ALB DNS name outputs
output "t_hp_front_alb_dns_name" {
  value = length(aws_alb.t_hp_front_alb) > 0 ? aws_alb.t_hp_front_alb[0].dns_name : ""
}

output "t_hp_admin_alb_dns_name" {
  value = length(aws_alb.t_hp_admin_alb) > 0 ? aws_alb.t_hp_admin_alb[0].dns_name : ""
}
