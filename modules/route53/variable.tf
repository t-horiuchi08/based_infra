variable "environment" {
  description = "The environment to deploy the resources to"
  type        = string
}
variable "domain_name" {
  description = "The domain name to use for the Route 53 hosted zone"
  type        = string
}
variable "ecs_app_alb_name" {
  description = "The name of the ECS application load balancer"
  type        = string
}
variable "app_name" {
  description = "The name of the application"
  type        = string
}

variable "t_sample_domain_name" {
    description = "The domain name to use for the Route 53 hosted zone"
    type        = string
}

variable "ecs_alb_dns_name" {
    description = "The DNS name of the ECS application load balancer"
    type        = string
}

variable "ecs_alb_zone_id" {
    description = "The zone ID of the ECS application load balancer"
    type        = string
}

variable "t_pocket_domain_name" {
    description = "The domain name to use for the Route 53 hosted zone"
    type        = string
}

variable "existing_t_pocket_zone_id" {
  type = string
  description = "既存のt-pocketゾーンID（本番環境用）"
  default = ""
}