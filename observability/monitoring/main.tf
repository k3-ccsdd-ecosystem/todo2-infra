locals {
  # しきい値は、発報試験の変数 alert_test_thresholds に自分の ALT の ID があればその値、
  # 無ければアラート一覧（docs/09-observability/alerts.md）のしきい値を使う（構成規約）
  alt1_threshold = lookup(var.alert_test_thresholds, "ALT-1", 1)   # 応答時間 1 秒（SLI-1）
  alt2_threshold = lookup(var.alert_test_thresholds, "ALT-2", 1)   # 外形監視の失敗が 1 回以上（SLI-2）
  alt3_threshold = lookup(var.alert_test_thresholds, "ALT-3", 100) # 取り込み量 100 GB（SLI-3）
}

# ---------------------------------------------------------------------------
# SLI-2 の計測元: BE の外形監視（Synthetics の ping）
# 到達性（停止の検知）を Tokyo の公開ロケーションから 1 分ごとに ping で見る
# 宛先は 8-2 の「疎通の確認」のヘルスチェック（be_url + /health。200 を返す）。
# BE は / に 404 を返すため、ping の結果が SUCCESS になるパスを宛先にする
# ---------------------------------------------------------------------------

resource "newrelic_synthetics_monitor" "be_reachability" {
  name             = var.synthetics_monitor_name
  type             = "SIMPLE"
  uri              = "${var.be_url}/health"
  period           = "EVERY_MINUTE"
  status           = "ENABLED"
  locations_public = ["AP_NORTHEAST_1"]
}

# SLI-3 の計測元（New Relic の月間のデータ取り込み量）は New Relic の使用量
# （NrConsumption）という基盤のデータで、作るリソースを持たない。ALT-3 の条件が
# このデータを問い合わせる

# ---------------------------------------------------------------------------
# アラートの入れ物（アラート条件を束ねる。newrelic_nrql_alert_condition は policy_id を要する）
# ---------------------------------------------------------------------------

resource "newrelic_alert_policy" "monitoring" {
  name = "monitoring"

  # 1 条件に 1 イシュー。既定の PER_POLICY では、1 つのイシューが開いている間に別の
  # 条件が発報すると同じイシューに足され、開いたときの通知が届かない（構成規約 L391）
  incident_preference = "PER_CONDITION"
}

# ---------------------------------------------------------------------------
# ALT-1 タスク一覧取得の応答時間の超過（SLI-1 を見る。1 秒を超える、評価の窓 5 分）
# ---------------------------------------------------------------------------

resource "newrelic_nrql_alert_condition" "alt1" {
  policy_id                    = newrelic_alert_policy.monitoring.id
  type                         = "static"
  name                         = "ALT-1 task list response time over threshold"
  enabled                      = true
  violation_time_limit_seconds = 3600

  # 集計の窓を評価の窓（5 分 = 300 秒）にし、event timer で 1 つの窓で判定する（構成規約 L387）
  aggregation_window = 300
  aggregation_method = "event_timer"
  aggregation_timer  = 300

  nrql {
    query = "SELECT max(duration) FROM Transaction WHERE appName = '${var.apm_app_name}' AND request.method = 'GET' AND request.uri = '/todos'"
  }

  critical {
    operator              = "above"
    threshold             = local.alt1_threshold
    threshold_duration    = 300
    threshold_occurrences = "all"
  }
}

# ---------------------------------------------------------------------------
# ALT-2 BE の外形監視の失敗（停止の検知。SLI-2 を見る。失敗が 1 回以上、評価の窓 5 分）
# ---------------------------------------------------------------------------

resource "newrelic_nrql_alert_condition" "alt2" {
  policy_id                    = newrelic_alert_policy.monitoring.id
  type                         = "static"
  name                         = "ALT-2 backend synthetics check failure"
  enabled                      = true
  violation_time_limit_seconds = 3600

  # 集計の窓を評価の窓（5 分 = 300 秒）にし、event timer で 1 つの窓で判定する（構成規約 L387）
  aggregation_window = 300
  aggregation_method = "event_timer"
  aggregation_timer  = 300

  # 数える条件を filter(count(*), WHERE …) に入れ、対象を選ぶ条件だけを WHERE に置く。
  # 一致が無い窓は 0 を返し、失敗が止むと条件が回復する（構成規約 L388）
  nrql {
    query = "SELECT filter(count(*), WHERE result != 'SUCCESS') FROM SyntheticCheck WHERE monitorName = '${var.synthetics_monitor_name}'"
  }

  critical {
    operator              = "above_or_equals"
    threshold             = local.alt2_threshold
    threshold_duration    = 300
    threshold_occurrences = "all"
  }
}

# ---------------------------------------------------------------------------
# ALT-3 New Relic のデータ取り込み量の無料枠の超過（SLI-3 を見る。100 GB を超える、評価の窓 1 時間）
# SLI-3 の NRQL は SINCE this month で当月の累計を意味づけるため、窓の中の合計に
# 置き換えず、当月の累計を返すイベント NrMTDConsumption の latest を使う（構成規約 L389）
# ---------------------------------------------------------------------------

resource "newrelic_nrql_alert_condition" "alt3" {
  policy_id                    = newrelic_alert_policy.monitoring.id
  type                         = "static"
  name                         = "ALT-3 New Relic data ingest over free tier"
  enabled                      = true
  violation_time_limit_seconds = 86400

  # 集計の窓を評価の窓（1 時間 = 3600 秒）にし、event timer で 1 つの窓で判定する。
  # 集計のタイマーは 1200 を超えるため 1200 にする（構成規約 L387）
  aggregation_window = 3600
  aggregation_method = "event_timer"
  aggregation_timer  = 1200

  nrql {
    query = "SELECT latest(GigabytesIngested) FROM NrMTDConsumption WHERE productLine = 'DataPlatform'"
  }

  critical {
    operator              = "above"
    threshold             = local.alt3_threshold
    threshold_duration    = 3600
    threshold_occurrences = "all"
  }
}

# ---------------------------------------------------------------------------
# 通知（アラート一覧の「通知」。所有者のメールアドレスにメールで送る）
# ---------------------------------------------------------------------------

resource "newrelic_notification_destination" "email" {
  name = "monitoring-email"
  type = "EMAIL"

  property {
    key   = "email"
    value = var.alert_email
  }
}

resource "newrelic_notification_channel" "email" {
  name           = "monitoring-email"
  type           = "EMAIL"
  destination_id = newrelic_notification_destination.email.id
  product        = "IINT"

  property {
    key   = "subject"
    value = "{{ issueTitle }}"
  }
}

resource "newrelic_workflow" "monitoring" {
  name                  = "monitoring"
  muting_rules_handling = "NOTIFY_ALL_ISSUES"

  issues_filter {
    name = "monitoring-policy"
    type = "FILTER"

    predicate {
      attribute = "labels.policyIds"
      operator  = "EXACTLY_MATCHES"
      values    = [newrelic_alert_policy.monitoring.id]
    }
  }

  destination {
    channel_id = newrelic_notification_channel.email.id
  }
}

# ---------------------------------------------------------------------------
# ダッシュボード（D31。SLI-1〜SLI-3 の実測を 1 画面で見る。段階 10 がここで実測する）
# アカウント ID はウィジェットに書かず、provider のアカウント（環境変数で渡す）を使う
# ---------------------------------------------------------------------------

resource "newrelic_one_dashboard" "monitoring" {
  name = "monitoring"

  page {
    name = "SLI"

    # SLI-1 タスク一覧取得の応答時間（APM のトランザクションの応答時間）
    widget_line {
      title  = "SLI-1 task list response time (max duration)"
      row    = 1
      column = 1
      width  = 4
      height = 3

      nrql_query {
        query = "SELECT max(duration) FROM Transaction WHERE appName = '${var.apm_app_name}' AND request.method = 'GET' AND request.uri = '/todos' TIMESERIES"
      }
    }

    # SLI-2 BE の外形監視の到達性（SUCCESS 以外の回数）
    widget_line {
      title  = "SLI-2 backend synthetics failures"
      row    = 1
      column = 5
      width  = 4
      height = 3

      nrql_query {
        query = "SELECT count(*) FROM SyntheticCheck WHERE monitorName = '${var.synthetics_monitor_name}' AND result != 'SUCCESS' TIMESERIES"
      }
    }

    # SLI-3 New Relic の当月のデータ取り込み量
    widget_billboard {
      title  = "SLI-3 New Relic data ingest this month (GB)"
      row    = 1
      column = 9
      width  = 4
      height = 3

      nrql_query {
        query = "SELECT sum(GigabytesIngested) FROM NrConsumption SINCE this month"
      }
    }
  }
}
