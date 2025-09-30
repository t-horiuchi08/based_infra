variable "environment" {
  description = "デプロイ環境名（staging, production等）"
  type        = string
}

variable "region" {
  description = "AWSリージョン"
  type        = string
  default     = "ap-northeast-1"
} 
