# state は S3 に置く。bucket はコミットせず terraform init -backend-config="bucket=<state のバケット>" で渡す（CI は secret TF_STATE_BUCKET）
terraform {
  backend "s3" {
    key          = "todo2-infra/poc/terraform.tfstate"
    region       = "ap-northeast-1"
    encrypt      = true
    use_lockfile = true
  }
}
