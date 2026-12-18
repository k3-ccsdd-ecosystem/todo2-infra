# 発報試験結果: 個人用 ToDo アプリ

## 参照元

- `docs/09-observability/alerts.md`
- `docs/09-observability/runbook.md`

## 試験

| アラート | 方法 | 発報の操作 | 通知の受信 | 戻した確認 | 結果 |
|---|---|---|---|---|---|
| ALT-1 | しきい値の一時変更 | https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/50073308527 | 2026-12-17T14:30:00Z、kokko333、渡した人: kokko333（代行） | https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/50128374070（試験のしきい値の変数なし） | 合格 |
| ALT-2 | BE の停止 | 2026-12-17T13:37:59Z | 2026-12-17T13:45:00Z、kokko333、渡した人: kokko333（代行） | 2026-12-17T13:50:31Z、SLI の回復を確かめた | 合格 |
| ALT-3 | しきい値の一時変更 | https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/50073308527 | 2026-12-17T17:44:00Z、kokko333、渡した人: kokko333（代行） | https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/50128374070（試験のしきい値の変数なし） | 合格 |
