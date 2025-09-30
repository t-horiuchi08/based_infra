output "s3_bucket_id" {
  value = aws_s3_bucket.batch_bucket.id
}

output "s3_bucket" {
  value = aws_s3_bucket.batch_bucket.bucket
}

output "t_hp_static_bucket_name" {
  value = length(aws_s3_bucket.t_hp_static_bucket) > 0 ? aws_s3_bucket.t_hp_static_bucket[0].bucket : ""
}

output "t_hp_static_bucket_domain_name" {
  value = length(aws_s3_bucket.t_hp_static_bucket) > 0 ? aws_s3_bucket.t_hp_static_bucket[0].bucket_domain_name : ""
}

output "t_hp_static_bucket_id" {
  value = length(aws_s3_bucket.t_hp_static_bucket) > 0 ? aws_s3_bucket.t_hp_static_bucket[0].id : ""
}