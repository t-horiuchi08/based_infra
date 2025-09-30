variable "app_name" {
  description = "The name of the application"
  type = string
}
variable "domain_name" {
  description = "The domain name to use for the Route 53 hosted zone"
  type = string
}
variable "is_overwrite" {
  description = "Whether to overwrite the existing Route 53 hosted zone"
  type = bool
}

variable "t_sample_domain_name" {
  description = "The domain name to use for the Route 53 hosted zone"
  type = string
}
variable "t_sample_zone_zone_id" {
    description = "The zone ID of the ECS application load balancer"
    type = string
}
variable "t_pocket_domain_name" {
  description = "The domain name to use for the Route 53 hosted zone"
  type = string
}
variable "t_pocket_zone_id" {
  description = "The zone ID of the ECS application load balancer"
  type = string
}

variable "environment" {
  type        = string
  description = "環境名 (staging, production)"
}

variable "t_hp_domain_name" {
  description = "The domain name to use for outer dns"
  type = string
}

variable "enable_https" {
  description = "Whether to enable https"
  type = bool
  default = false
}
variable "deploy_flg" {
  description = "Deploy Flag"
  type        = bool
  default     = false
}