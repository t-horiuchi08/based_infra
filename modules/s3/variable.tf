variable "environment" {
    description = "The environment name"
    type        = string
}
variable "enable_https" {
  description = "Enable HTTPS"
  type        = bool
  default     = false
}

variable "deploy_flg" {
  description = "Deploy Flag"
  type        = bool
  default     = false
}

variable "t_hp_admin_domain" {
  description = "T-HP Admin Domain"
  type        = string
  default     = ""
}

variable "t_hp_front_server_name" {
  description = "T-HP Front Domain"
  type        = string
  default     = ""
}