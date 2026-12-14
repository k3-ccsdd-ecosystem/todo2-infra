data "aws_caller_identity" "current" {}

locals {
  # バケット名を全体で一意にするため、接頭辞にアカウント ID とリージョンを付ける（bootstrap と同じ付け方）
  bucket_name = "${var.name_prefix}-fe-${data.aws_caller_identity.current.account_id}-${var.region}"
}

# ---------------------------------------------------------------------------
# RES-1 FE の静的ファイルの配信元（非公開・暗号化の S3 バケット）
# ---------------------------------------------------------------------------

resource "aws_s3_bucket" "fe" {
  bucket = local.bucket_name
}

# 直接の公開をすべて止める（NFR-16）
resource "aws_s3_bucket_public_access_block" "fe" {
  bucket = aws_s3_bucket.fe.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 保存の暗号化（NFR-13）
resource "aws_s3_bucket_server_side_encryption_configuration" "fe" {
  bucket = aws_s3_bucket.fe.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# ---------------------------------------------------------------------------
# RES-2 FE の HTTPS 配信（OAC で RES-1 から読む CloudFront の配信。NFR-12、NFR-16）
# ---------------------------------------------------------------------------

resource "aws_cloudfront_origin_access_control" "fe" {
  name                              = "${local.bucket_name}-oac"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# AWS が管理するキャッシュポリシー（静的配信向け）
data "aws_cloudfront_cache_policy" "optimized" {
  name = "Managed-CachingOptimized"
}

resource "aws_cloudfront_distribution" "fe" {
  enabled             = true
  comment             = "${var.name_prefix} FE"
  default_root_object = "index.html"
  price_class         = "PriceClass_200"

  origin {
    domain_name              = aws_s3_bucket.fe.bucket_regional_domain_name
    origin_id                = "fe-s3"
    origin_access_control_id = aws_cloudfront_origin_access_control.fe.id
  }

  default_cache_behavior {
    target_origin_id       = "fe-s3"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    cache_policy_id        = data.aws_cloudfront_cache_policy.optimized.id
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }
}

# RES-1 のバケットポリシー: RES-2 の OAC からの読み取りだけを許す（非公開を保ち、CloudFront 経由でのみ読む。NFR-16）
data "aws_iam_policy_document" "fe_bucket" {
  statement {
    sid       = "AllowCloudFrontOACRead"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.fe.arn}/*"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.fe.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "fe" {
  bucket = aws_s3_bucket.fe.id
  policy = data.aws_iam_policy_document.fe_bucket.json

  # パブリックアクセスのブロックを先に効かせてからポリシーを付ける
  depends_on = [aws_s3_bucket_public_access_block.fe]
}
