# 稼働記録: 個人用 ToDo アプリ

## 参照元

- `docs/08-infra/environments.md`
- `docs/08-infra/deploy.md`

## apply

| 実行の URL | コミット | 日時 | 結果 |
|---|---|---|---|
| https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/49327636741 | be05223546d952363bc3060e24a77ba5699ca774 | 2026-12-14T15:53:51Z | 合格 |

## デプロイ

| 対象 | 実行の URL | コミット | 日時 | 結果 |
|---|---|---|---|---|
| fe | https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/49336349812 | c09fcc75b1f565297aa33cad75fa0fd7e30454ae | 2026-12-14T16:33:49Z | 合格 |
| be | https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/49336349812 | 5e6ef1f08f25cd5c966f6d71c70baf2d415d2fb0 | 2026-12-14T16:33:49Z | 合格 |

## 疎通

| 確認 | URL | 応答 | 結果 |
|---|---|---|---|
| ヘルスチェック | `be_url` の `/health` | 200、本文 `{"status":"ok"}` | 合格 |
| 代表画面 | `fe_url` の `/` | 200、FE の HTML（タスク一覧の画面） | 合格 |
| 代表 API | `be_url` の `/todos`（API-1） | 200、Todo の配列 | 合格 |
