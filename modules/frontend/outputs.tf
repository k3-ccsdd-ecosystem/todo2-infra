output "bucket_name" {
  description = "FE の配信元の S3 バケット名"
  value       = aws_s3_bucket.fe.bucket
}

output "distribution_id" {
  description = "FE の CloudFront の配信の ID"
  value       = aws_cloudfront_distribution.fe.id
}

output "url" {
  description = "FE の URL（https:// で始まる）"
  value       = "https://${aws_cloudfront_distribution.fe.domain_name}"
}
