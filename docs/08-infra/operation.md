# 稼働記録: 個人用 ToDo アプリ

## 参照元

- `docs/08-infra/environments.md`
- `docs/08-infra/deploy.md`

## apply

| 実行の URL | コミット | 日時 | 結果 |
|---|---|---|---|
| https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/49234062525 | dc8e8f2b147bf43139994e3d6335337718364470 | 2026-12-14T07:18:16Z | 合格 |
| https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/49245877298 | 8e44c7c583f6d5a92d7cdc6c7ed867ab98c3f59e | 2026-12-14T08:37:22Z | 合格 |
| https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/49327636741 | be05223546d952363bc3060e24a77ba5699ca774 | 2026-12-14T15:53:51Z | 合格 |
| https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/49480591875 | 4f4fd48307744a8688f8affbdec7acfabc39f512 | 2026-12-15T06:35:47Z | 合格 |

## デプロイ

| 対象 | 実行の URL | コミット | 日時 | 結果 |
|---|---|---|---|---|
| fe | https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/49551993695 | 41e19552aecbec1441395577fc8a28784bcfb31b | 2026-12-15T13:32:38Z | 合格 |
| be | https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/49551993695 | ee0848b87e2ad031c1d866e4ad829e095fb50a6c | 2026-12-15T13:32:38Z | 合格 |

## 疎通

| 確認 | URL | 応答 | 結果 |
|---|---|---|---|
| ヘルスチェック | `be_url` の `/health` | 200、本文 `{"status":"ok"}` | 合格 |
| 代表画面 | `fe_url` の `/` | 200、FE の HTML（タスク一覧の画面） | 合格 |
| 代表 API | `be_url` の `/todos`（API-1） | 200、Todo の配列 | 合格 |
