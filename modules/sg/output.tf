output "alb_security_group_id" {
  value = aws_security_group.alb_security_group.id
}

output "ecs_app_security_group_id" {
  value = aws_security_group.ecs_app_security_group.id
}

output "ecs_batch_security_group_id" {
  value = aws_security_group.ecs_batch_security_group.id
}

output "rds_security_group_id" {
  value = aws_security_group.rds_security_group.id
}
output "nlb_security_group_id" {
  value = aws_security_group.nlb_security_group.id
}
output "nat_security_group_id" {
  value = aws_security_group.nat_instance_sg.id
}

/**
t-hp用
*/
output "t_hp_front_alb_security_group_id" {
  value = aws_security_group.t_hp_front_alb_security_group.id
}
output "t_hp_admin_alb_security_group_id" {
  value = aws_security_group.t_hp_admin_alb_security_group.id
}
output "t_hp_front_ecs_security_group_id" {
  value = aws_security_group.t_hp_front_ecs_security_group.id
}
output "t_hp_admin_ecs_security_group_id" {
  value = aws_security_group.t_hp_admin_ecs_security_group.id
}

output "redis_security_group_id" {
  value = aws_security_group.redis_security_group.id
}