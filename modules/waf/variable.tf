variable "environment" {
  type = string
  description = "Environment"
}
variable "ecs_app_alb_arn" {
  type = string
  description = "ECS App ALB ARN"
}

variable "t_hp_front_alb_arn" {
  type = string
  description = "T-HP Front ALB ARN"
  default = ""
}

variable "t_hp_admin_alb_arn" {
  type = string
  description = "T-HP Admin ALB ARN" 
  default = ""
}

# アップロードパス設定（後で変更可能）
variable "admin_upload_paths" {
  type = list(string)
  description = "Admin upload paths for large file uploads (regex patterns)"
  default = [
    "^/api/admin/upload",
    "^/api/cms/media", 
    "^/upload",
    "^/admin/files",
    "^/api/files",
    "^/cms/upload"
  ]
}
variable "deploy_flg" {
  description = "Deploy Flag"
  type        = bool
  default     = false
}