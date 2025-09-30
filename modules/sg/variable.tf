variable "environment" {
  type = string
  description = "The environment name"
}
variable "vpc_name" {
  type = string
  description = "The name of the VPC"
}
variable "alb_name" {
  type = string
  description = "The name of the ALB"
}
variable "ecs_app_sg_name" {
  type = string
  description = "The name of the ECS application security group"
}
variable "ecs_batch_sg_name" {
  type = string
  description = "The name of the ECS batch security group"

}
variable "batch_security_group_ingress_cidrs" {
  description = "List of CIDR blocks allowed to access the ECS batch tasks"
  type        = list(string)
}
variable "rds_name" {
    type = string
    description = "The name of the RDS instance"
}
variable "ecs_container_port__nginx" {
  type = number
  description = "The port number of the ECS container"
}
variable "ecs_container_port__php_build" {
  type = number
  description = "The port number of the ECS container"
}
variable "ecs_container_port__php_fpm" {
  type = number
  description = "The port number of the ECS container"
}
variable "private_subnet_cidrs" {
  type = list(string)
  description = "The CIDR block of the private subnet"
}

