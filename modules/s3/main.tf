resource "aws_s3_bucket" "batch_bucket" {
  bucket = "${var.environment}-batch"
  tags = {
    Name = "${var.environment}-batch"
  }
}

// バージョニングを無効にする
resource "aws_s3_bucket_versioning" "batch_versioning" {
  bucket = aws_s3_bucket.batch_bucket.bucket
  versioning_configuration {
    status = "Disabled"
  }
}
// サーバサイド暗号化を設定する
resource "aws_s3_bucket_server_side_encryption_configuration" "batch_sse" {
  bucket = aws_s3_bucket.batch_bucket.bucket
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
// パブリックアクセスをブロックする
resource "aws_s3_bucket_public_access_block" "batch_public_access_block" {
  bucket = aws_s3_bucket.batch_bucket.bucket
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}
// S3バケットアクセス用のIAMポリシー
resource "aws_s3_bucket_policy" "batch_policy" {
  bucket = aws_s3_bucket.batch_bucket.id

  policy = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
      {
        "Effect": "Allow",
        "Principal": {
          "AWS": "*"
        },
        "Action": "s3:GetObject",
        "Resource": "arn:aws:s3:::${aws_s3_bucket.batch_bucket.bucket}/*"
      }
    ]
  })
}

/**
t-hp用
*/
// 静的ファイル用
resource "aws_s3_bucket" "t_hp_static_bucket" {
  count = var.environment == "staging" ? 1 : 0
  bucket = "${var.environment}-t-hp-static"
  tags = {
    Name = "${var.environment}-t-hp-static"
  }
}

// バージョニングを無効にする
resource "aws_s3_bucket_versioning" "t_hp_static_versioning" {
  count = var.environment == "staging" ? 1 : 0
  bucket = aws_s3_bucket.t_hp_static_bucket[0].bucket
  versioning_configuration {
    status = "Disabled"
  }
}

// サーバサイド暗号化を設定する
resource "aws_s3_bucket_server_side_encryption_configuration" "t_hp_static_sse" {
  count = var.environment == "staging" ? 1 : 0
  bucket = aws_s3_bucket.t_hp_static_bucket[0].bucket
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

// パブリックアクセスをブロックする
resource "aws_s3_bucket_public_access_block" "t_hp_static_public_access_block" {
  count = var.environment == "staging" ? 1 : 0
  bucket = aws_s3_bucket.t_hp_static_bucket[0].bucket
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

// CORS設定
resource "aws_s3_bucket_cors_configuration" "t_hp_static_cors" {
  count = var.environment == "staging" ? 1 : 0
  bucket = aws_s3_bucket.t_hp_static_bucket[0].id

  cors_rule {
    allowed_headers = ["*"]
    allowed_methods = ["GET", "PUT", "POST", "HEAD"]
    allowed_origins = [
      "https://${var.t_hp_admin_domain}",
      "https://${var.t_hp_front_server_name}"
    ]
    expose_headers  = ["ETag"]
    max_age_seconds = 300
  }
}

// S3バケットアクセス用のIAMポリシー
resource "aws_s3_bucket_policy" "t_hp_static_policy" {
  count = var.environment == "staging" && var.deploy_flg ? 1 : 0
  bucket = aws_s3_bucket.t_hp_static_bucket[0].id
  policy = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
      {
        "Effect": "Allow",
        "Principal": {
          "AWS": "*"
        },
        "Action": "s3:GetObject",
        "Resource": "arn:aws:s3:::${aws_s3_bucket.t_hp_static_bucket[0].bucket}/*"
      }
    ]
  })
}