# 監視のモジュールに渡す変数（構成規約「監視（段階 9）」）。
# alert_email は secret ALERT_EMAIL → TF_VAR_alert_email、
# alert_test_thresholds は変数 ALERT_TEST_THRESHOLDS（無ければ {}）→ TF_VAR_alert_test_thresholds で渡す

variable "alert_email" {
  description = "アラートの通知先のメールアドレス"
  type        = string
  sensitive   = true
}

variable "alert_test_thresholds" {
  description = "発報試験でしきい値を一時的に変える値（ALT の ID → しきい値）"
  type        = map(number)
  default     = {}
}
