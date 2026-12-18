# Runbook: 個人用 ToDo アプリ

## 参照元

- `docs/09-observability/alerts.md`
- `docs/09-observability/sli.md`
- `docs/09-observability/operations.md`

## 初動

### 初動: ALT-1 タスク一覧取得の応答時間の超過

- 見るもの: SLI-1 タスク一覧取得の応答時間。APM エージェントのトランザクションの応答時間（`SELECT max(duration) FROM Transaction WHERE appName = '<BE の APM アプリ名>' AND request.method = 'GET' AND request.uri = '/todos'`）で計測する。
- 初動: 所有者が、New Relic の APM でタスク一覧取得（`GET /todos`）のトランザクションの応答時間と、同じ時間帯の BE のホスト（EC2）の CPU・メモリと、データベースのファイルの入出力を確認する。遅延の元を特定し、負荷が一時的なら収束を待ち、継続するなら原因（データ量、ホストの資源）に応じて対処する。
- 回復の確かめ方: SLI-1 の応答時間が 1 秒以内に戻り、評価の窓（5 分）でしきい値を超えなくなる。
- 連絡: なし（エスカレーションの連絡先が無い）。

### 初動: ALT-2 BE の外形監視の失敗（停止の検知）

- 見るもの: SLI-2 BE の外形監視の到達性（停止の検知）。Synthetics（ping）（`SELECT count(*) FROM SyntheticCheck WHERE monitorName = '<BE の外形監視の名前>' AND result != 'SUCCESS'`）で計測する。
- 初動: 所有者が、BE の到達性を確認する。BE のホスト（EC2）が停止していれば起動し、ユニット `app` が止まっていれば Systems Manager で再開する（`systemctl start app`）。発報試験で BE を止めたとき（ユニットの停止は `systemctl stop app`）も、この初動で `systemctl start app` により再開する。
- 回復の確かめ方: SLI-2 の外形監視（ping）の結果が SUCCESS に戻り、評価の窓（5 分）で失敗が出なくなる。
- 連絡: なし（エスカレーションの連絡先が無い）。

### 初動: ALT-3 New Relic のデータ取り込み量の無料枠の超過

- 見るもの: SLI-3 New Relic の月間のデータ取り込み量。New Relic の使用量（`SELECT sum(GigabytesIngested) FROM NrConsumption SINCE this month`）で計測する。
- 初動: 所有者が、New Relic の使用量で取り込み量の多いデータ源を確認し、不要なログ・メトリクスの送信を減らして取り込みの増え方を抑える。
- 回復の確かめ方: 当月のデータ取り込み量が 100 GB 以内に収まる。当月の累計のため即時には下がらず、取り込みの増え方が止まったことと、翌月の集計のリセットで確かめる。
- 連絡: なし（エスカレーションの連絡先が無い）。
