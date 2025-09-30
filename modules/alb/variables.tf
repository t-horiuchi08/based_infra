variable "environment" {
    description = "The environment"
    type        = string
}
variable "ecs_app_alb_name" {
    description = "The name of the ECS application ALB"
    type        = string
}
variable "alb_security_group_id" {
    description = "The name of the security group for the ALB"
    type        = string
}
variable "vpc_id" {
    description = "The VPC ID"
    type        = string
}
variable "alb_name" {
    description = "The name of the ALB"
    type        = string
    default     = "alb"
}
variable "public_subnets" {
    description = "The public subnets"
    type        = list(string)
}
variable "t_sample_domain_name" {
    description = "The domain name"
    type        = string
}
variable "app_name" {
    description = "The name of the application"
    type        = string
}

# 7/13追加
variable "nlb_security_group_id" {
    description = "The name of the security group for the NLB"
    type        = string
}
variable "ecs_container_port__nginx" {
    description = "The port of the ECS container"
    type        = string

}
variable "public_subnet_ids" {
    description = "The public subnets"
    type        = list(string)

}
variable "enable_deletion_protection" {
    description = "Enable deletion protection"
    type        = bool
    default     = false
}
variable "ecs_batch_nlb_name" {
    description = "The name of the ECS batch NLB"
    type        = string
}
variable "private_subnets" {
    description = "The private subnets"
    type        = list(string)
}
variable "t_pocket_domain_name" {
  description = "T-Pocket用ドメイン名"
  type        = string
  default     = ""
} 
/**
t-hp用
*/
variable "enable_https" {
  description = "t-hp front用のHTTPSを有効にするかどうか"
  type        = bool
  default     = false
}
variable "t_hp_front_acm_certificate_arn" {
  description = "t-hp front用のACM証明書のARN"
  type        = string
}
variable "t_hp_admin_acm_certificate_arn" {
  description = "t-hp admin用のACM証明書のARN"
  type        = string
}
variable "t_hp_front_alb_security_group_id" {
  description = "t-hp front用のALBのセキュリティグループのID"
  type        = string
}
variable "t_hp_admin_alb_security_group_id" {
  description = "t-hp admin用のALBのセキュリティグループのID"
  type        = string
}
variable "deploy_flg" {
  description = "Deploy Flag"
  type        = bool
  default     = false
}