locals {
  # 環境の値はコードに書く（構成規約）
  name_prefix = "todo2"
  region      = "ap-northeast-1"
}

module "frontend" {
  source = "../../modules/frontend"

  name_prefix = local.name_prefix
  region      = local.region
}

module "backend" {
  source = "../../modules/backend"

  name_prefix = local.name_prefix
  region      = local.region
  # BE が許可する FE の配信元（CORS_ORIGIN）に FE の CloudFront の URL を渡す
  cors_origin = module.frontend.url
}
