output "url" {
  description = "BE の URL（https:// で始まる。アカウント ID を含まない）"
  value       = "https://${aws_cloudfront_distribution.be.domain_name}"
}

output "instance_id" {
  description = "BE の EC2 のインスタンスの ID"
  value       = aws_instance.be.id
}

output "artifact_bucket_name" {
  description = "BE の配布物を置く S3 バケット名（アカウント ID を含む）"
  value       = aws_s3_bucket.artifacts.bucket
  sensitive   = true
}
