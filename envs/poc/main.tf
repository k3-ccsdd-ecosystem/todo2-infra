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
