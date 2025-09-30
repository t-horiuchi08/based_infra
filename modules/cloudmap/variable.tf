variable "vpc_name" {
  description = "The name of the VPC"
  type        = string
}
variable "environment" {
  description = "The environment for the VPC"
  type        = string
}
variable "ecs_service_name__app" {
  description = "The name of the ECS service"
  type        = string
}
variable "app_name" {
  description = "The name of the application"
  type        = string
}
variable "t_pocket_app_name" {
  description = "The name of the T-Pocket app"
  type        = string
}
variable "ecs_service_name__t_pocket_app" {
  description = "The name of the ECS service"
  type        = string
}
/**
t-hp専用
*/
variable "t_hp_app_name" {
  description = "The name of the T-HP app"
  type        = string
}
variable "deploy_flg" {
  description = "Deploy Flag"
  type        = bool
  default     = false
}