variable "environment" {
  description = "Environment"
  type        = string
}
variable "enable_https" {
  description = "Enable HTTPS"
  type        = bool
  default     = false
}
variable "t_hp_s3_bucket_domain_name" {
  description = "T-HP S3 Bucket Domain Name"
  type        = string
}
variable "t_hp_s3_bucket_id" {
  description = "T-HP S3 Bucket ID"
  type        = string
}

variable "cloudfront_web_acl_arn" {
  description = "CloudFront Web ACL ARN (scope=CLOUDFRONT)"
  type        = string
}
variable "deploy_flg" {
  description = "Deploy Flag"
  type        = bool
  default     = false
}

variable "t_hp_front_alb_dns_name" {
  description = "T-HP Front ALB DNS Name"
  type        = string
  default     = ""
}

variable "t_hp_domain_name" {
  description = "T-HP Domain Name"
  type        = string
}