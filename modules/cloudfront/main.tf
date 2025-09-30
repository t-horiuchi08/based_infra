/**
t-hp用
*/

// S3 Origin Access Control
resource "aws_cloudfront_origin_access_control" "t_hp_s3_oac" {
    count = var.environment == "staging" && var.t_hp_s3_bucket_domain_name != "" && var.t_hp_front_alb_dns_name != "" ? 1 : 0
    name = "${var.environment}-t-hp-s3-oac"
    description = "OAC for T-HP S3 static assets"
    origin_access_control_origin_type = "s3"
    signing_behavior = "always"
    signing_protocol = "sigv4"
}

// 静的ファイル用
resource "aws_cloudfront_distribution" "t_hp_static_distribution" {
  count = var.environment == "staging" && var.t_hp_s3_bucket_domain_name != "" && var.t_hp_front_alb_dns_name != "" ? 1 : 0

  // ToDo:クライアントが設定次第コメントアウトを戻す。
  # aliases = [
  #   "cdn.${var.t_hp_domain_name}",
  #   "*.cdn.${var.t_hp_domain_name}"
  # ]
  # S3 Origin for static assets
  origin {
      domain_name = var.t_hp_s3_bucket_domain_name
      origin_id = "S3-${var.t_hp_s3_bucket_id}"
      origin_access_control_id = aws_cloudfront_origin_access_control.t_hp_s3_oac[0].id
  }
  
  # ALB Origin for dynamic content
  origin {
      domain_name = var.t_hp_front_alb_dns_name
      origin_id = "ALB-${var.environment}-t-hp-front"
      custom_origin_config {
        http_port              = 80
        https_port             = 443
        origin_protocol_policy = var.enable_https ? "https-only" : "http-only"
        origin_ssl_protocols   = ["TLSv1.2"]
      }
  }
  enabled             = true
  is_ipv6_enabled     = true
  comment             = "${var.environment} Static Assets Distribution"
  default_cache_behavior {
    allowed_methods  = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3-${var.t_hp_s3_bucket_id}"

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = var.enable_https ? "redirect-to-https" : "allow-all"
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
    compress               = true
  }

  # 原寸画像（大容量画像を含む）のキャッシュ動作
  ordered_cache_behavior {
    path_pattern     = "/images/originals/*"
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3-${var.t_hp_s3_bucket_id}"

    forwarded_values {
      query_string = true
      headers      = ["Origin", "Access-Control-Request-Headers", "Access-Control-Request-Method"]
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = var.enable_https ? "redirect-to-https" : "allow-all"
    min_ttl                = 0
    default_ttl            = 2592000  # 30 days cache for original images
    max_ttl                = 31536000 # 1 year max cache
    compress               = true
  }

  # サムネイル画像のキャッシュ動作（更新頻度を考慮した短めのキャッシュ）
  ordered_cache_behavior {
    path_pattern     = "/images/thumbnails/*"
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3-${var.t_hp_s3_bucket_id}"

    forwarded_values {
      query_string = true
      headers      = ["Origin", "Access-Control-Request-Headers", "Access-Control-Request-Method"]
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = var.enable_https ? "redirect-to-https" : "allow-all"
    min_ttl                = 0
    default_ttl            = 3600    # 1 hour cache for thumbnails
    max_ttl                = 86400   # 1 day max cache
    compress               = true
  }

  # Cache behavior for PDFs and documents (non-video files)
  ordered_cache_behavior {
    path_pattern     = "/documents/*"
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3-${var.t_hp_s3_bucket_id}"

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = var.enable_https ? "redirect-to-https" : "allow-all"
    min_ttl                = 0
    default_ttl            = 86400   # 1 day cache for PDFs
    max_ttl                = 31536000 # 1 year max cache
    compress               = false   # Don't compress PDFs
  }

  # Cache behavior for videos (dedicated video folder)
  ordered_cache_behavior {
    path_pattern     = "/videos/*"
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3-${var.t_hp_s3_bucket_id}"

    forwarded_values {
      query_string = true
      headers      = ["Origin", "Access-Control-Request-Headers", "Access-Control-Request-Method", "Range"]
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = var.enable_https ? "redirect-to-https" : "allow-all"
    min_ttl                = 0
    default_ttl            = 2592000  # 30 days cache for videos
    max_ttl                = 31536000 # 1 year max cache
    compress               = false    # Don't compress videos
  }

  # Cache behavior for dynamic content (API, HTML pages)
  ordered_cache_behavior {
    path_pattern     = "/api/*"
    allowed_methods  = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "ALB-${var.environment}-t-hp-front"

    forwarded_values {
      query_string = true
      headers      = ["*"]
      cookies {
        forward = "all"
      }
    }

    viewer_protocol_policy = var.enable_https ? "redirect-to-https" : "allow-all"
    min_ttl                = 0
    default_ttl            = 0       # No cache for API
    max_ttl                = 0       # No cache for API
    compress               = true
  }

  # Cache behavior for HTML pages
  ordered_cache_behavior {
    path_pattern     = "*.html"
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "ALB-${var.environment}-t-hp-front"

    forwarded_values {
      query_string = true
      headers      = ["CloudFront-Forwarded-Proto", "Host"]
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = var.enable_https ? "redirect-to-https" : "allow-all"
    min_ttl                = 0
    default_ttl            = 300     # 5 minutes cache for HTML
    max_ttl                = 3600    # 1 hour max cache
    compress               = true
  }

  # Geographic restrictions
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # SSL/TLS configuration
  viewer_certificate {
    # ToDo: 現在: デフォルト証明書を使用（独自ドメインなし）
    cloudfront_default_certificate = true

    // ToDo: DNS設定後: 独自ドメイン使用時は以下に変更
    # cloudfront_default_certificate = false
    # acm_certificate_arn = var.t_hp_cdn_acm_certificate_arn
    # ssl_support_method = "sni-only"
    # minimum_protocol_version = "TLSv1.2_2021"
  }

  # WAF association (CloudFront専用WAF - 検証環境では無効)
  web_acl_id = var.environment == "staging" ? var.cloudfront_web_acl_arn : null

  # Price class (use PriceClass_100 for cost optimization in Asia/Japan)
  price_class = "PriceClass_200"

  tags = {
    Name        = "${var.environment}-static-distribution"
  }
}
