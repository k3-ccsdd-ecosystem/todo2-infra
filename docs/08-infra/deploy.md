# デプロイ手順: 個人用 ToDo アプリ

## 参照元

- `docs/07-nfr/inputs.md`
- `docs/08-infra/environments.md`

## デプロイ

| 対象 | 元のコミット | workflow | 読む出力 | 確かめ方 |
|---|---|---|---|---|
| fe | 41e19552aecbec1441395577fc8a28784bcfb31b | `.github/workflows/deploy.yml` の job `build-fe`（6-3 のコミットをビルド）と `deploy-fe`（S3 と CloudFront に配る） | `fe_bucket_name`・`fe_distribution_id`（`deploy-fe`）、`be_url`（`read-outputs` が `build-fe` の `VITE_API_BASE_URL` へ渡す） | job `smoke` が `fe_url` の `/` を取得し、200 と FE の HTML を確かめる |
| be | ee0848b87e2ad031c1d866e4ad829e095fb50a6c | `.github/workflows/deploy.yml` の job `build-be`（5-7 のコミットをビルド）と `deploy-be`（S3 経由で SSM で EC2 に配る） | `be_instance_id`・`be_artifact_bucket_name`（`deploy-be`） | job `smoke` が `be_url` の `/health`（200、本文 `{"status":"ok"}`）と `/todos`（API-1、200、Todo の配列）を確かめる |

## ロールバック

所有者が、前に成功したデプロイの workflow（`deploy`）の実行を GitHub Actions で開き、Re-run all jobs で再実行する。元の実行のコミットの入力記録を読み直してビルドからやり直すため、artifact の保持期限（30 日）を過ぎていても動く。

7-2 の固定先（`docs/07-nfr/inputs.md` の「6-3 接続済み FE」と「5-7 実行環境要件」のコミット）を前の版に戻す必要が出たときは、所有者が入力記録を更新したうえで段階 7 の再判定を通し、そのコミットでデプロイをやり直す。
