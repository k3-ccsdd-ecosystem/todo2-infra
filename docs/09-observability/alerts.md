# アラート一覧: 個人用 ToDo アプリ

## 参照元

- `docs/09-observability/sli.md`
- `docs/09-observability/operations.md`

## 通知

| 通知 | 種類 | 値の置き場 | 受ける人 |
|---|---|---|---|
| 所有者のメールアドレス | メール | ALERT_EMAIL | kokko333 |

## アラート

| ID | アラート | SLI | 条件 | しきい値 | 評価の窓 | 通知 | モジュール |
|---|---|---|---|---|---|---|---|
| ALT-1 | タスク一覧取得の応答時間の超過 | SLI-1 | タスク一覧取得（`GET /todos`）の応答時間が上限を超える | 1 秒を超える | 5 分 | 所有者のメールアドレス | `observability/monitoring/` |
| ALT-2 | BE の外形監視の失敗（停止の検知） | SLI-2 | BE の外形監視（ping）の結果が SUCCESS 以外になる | 失敗が 1 回以上 | 5 分 | 所有者のメールアドレス | `observability/monitoring/` |
| ALT-3 | New Relic のデータ取り込み量の無料枠の超過 | SLI-3 | 当月のデータ取り込み量が無料枠を超える | 100 GB を超える | 1 時間 | 所有者のメールアドレス | `observability/monitoring/` |
</content>
</invoke>
