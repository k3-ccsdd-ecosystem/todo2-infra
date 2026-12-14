# デプロイの workflow が読む出力（構成規約「デプロイの workflow が読む出力」）

output "fe_bucket_name" {
  description = "FE の配信元の S3 バケット名（deploy-fe が読む。アカウント ID を含むため伏せる）"
  value       = module.frontend.bucket_name
  sensitive   = true
}

output "fe_distribution_id" {
  description = "FE の CloudFront の配信の ID（deploy-fe が読む）"
  value       = module.frontend.distribution_id
}

output "fe_url" {
  description = "FE の URL（smoke が読む）"
  value       = module.frontend.url
}

# be_* は modules/backend/（RES-3〜RES-8。別の stage-8 の Issue）で module.backend の値に差し替える。
# このモジュールは番号の最も小さい RES を持つため、環境の骨組みと出力の名前だけを置き、値は空にする。
output "be_url" {
  description = "BE の URL（read-outputs と smoke が読む）"
  value       = ""
}

output "be_instance_id" {
  description = "BE の EC2 のインスタンスの ID（deploy-be が読む）"
  value       = ""
}

output "be_artifact_bucket_name" {
  description = "BE の配布物を置く S3 バケット名（deploy-be が読む）"
  value       = ""
}
