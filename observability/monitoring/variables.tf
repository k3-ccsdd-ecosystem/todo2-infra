variable "alert_email" {
  description = "アラートの通知先のメールアドレス（通知先。構成規約で secret ALERT_EMAIL から TF_VAR_alert_email で渡す）"
  type        = string
  sensitive   = true
}

variable "alert_test_thresholds" {
  description = "発報試験でしきい値を一時的に変える値（ALT の ID → しきい値）。コードを変えずに試験するため、各アラート条件のしきい値を lookup でこの map から読む"
  type        = map(number)
  default     = {}
}

variable "apm_app_name" {
  description = "BE の APM アプリ名（NEW_RELIC_APP_NAME）。SLI-1 を見る ALT-1 の NRQL の appName に使う"
  type        = string
}

variable "synthetics_monitor_name" {
  description = "BE の外形監視（ping）の名前。SLI-2 の計測元の Synthetics モニターの名前と、SLI-2 を見る ALT-2 の NRQL の monitorName に使う"
  type        = string
}

variable "be_url" {
  description = "BE の URL。SLI-2 の外形監視（ping）が到達性を見る宛先に使う"
  type        = string
}
