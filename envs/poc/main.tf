locals {
  # 環境の値はコードに書く（構成規約）
  name_prefix = "todo2"
  region      = "ap-northeast-1"

  # BE の APM アプリ名（ALT-1 の NRQL の appName）と外形監視の名前（SLI-2 の Synthetics
  # モニターと ALT-2 の NRQL の monitorName）。BE のホストの計装（NEW_RELIC_APP_NAME）と
  # 同じ値にする
  apm_app_name            = "todo2-backend-poc"
  synthetics_monitor_name = "todo2-backend-ping-poc"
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
  # APM エージェント（SLI-1 の計測元）のアプリ名。監視のモジュールの ALT-1 の appName と同じ値にする
  apm_app_name = local.apm_app_name
}

# 監視のモジュール（別の root にせず同じ state に入れる。構成規約）
module "monitoring" {
  source = "../../observability/monitoring"

  alert_email             = var.alert_email
  alert_test_thresholds   = var.alert_test_thresholds
  apm_app_name            = local.apm_app_name
  synthetics_monitor_name = local.synthetics_monitor_name
  # SLI-2 の外形監視（ping）が到達性を見る宛先に BE の URL を渡す
  be_url = module.backend.url
}
