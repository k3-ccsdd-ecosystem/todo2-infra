# リリース記録: 個人用 ToDo アプリ

## 参照元

- `docs/12-release/plan.md`
- `docs/08-infra/environments.md`
- `gates/gate-12.md`

## 実施

| 項目 | 値 |
|---|---|
| 実行の URL | https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/50262782160 |
| 試行 | 1 |
| 環境 | poc |
| infra のコミット | 305b5b9bd39001a69115894682824f7da07ceeca |
| fe のコミット | 41e19552aecbec1441395577fc8a28784bcfb31b |
| be のコミット | ee0848b87e2ad031c1d866e4ad829e095fb50a6c |
| 開始日時 | 2026-12-18T09:05:38Z |
| 承認した人 | kokko333 |
| 結果 | 合格 |
| ロールバック | なし |

## 疎通

| 確認 | URL | 応答 | 結果 |
|---|---|---|---|
| ヘルスチェック | `be_url` の `/health` | 200、本文 `{"status":"ok"}` | 合格 |
| 代表画面 | `fe_url` の `/` | 200、FE の HTML（タスク一覧の画面） | 合格 |
| 代表 API | `be_url` の `/todos`（API-1） | 200、Todo の配列 | 合格 |

## 実施の履歴

| 種類 | 実行の URL | 試行 | fe | be | 開始日時 | 承認した人 | 結果 |
|---|---|---|---|---|---|---|---|
| リリース | https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/50262782160 | 1 | 41e19552aecbec1441395577fc8a28784bcfb31b | ee0848b87e2ad031c1d866e4ad829e095fb50a6c | 2026-12-18T09:05:38Z | kokko333 | 合格 |

## 不具合

なし（実施とロールバックに不合格の実行がない）
