# 環境とデプロイ方式: 個人用 ToDo アプリ

## 参照元

- `docs/07-nfr/requirements.md`
- `docs/08-infra/architecture.md`
- （入力）5-7 実行環境要件

## 環境

| 環境 | 用途 | リージョン | GitHub の environment | 承認者 |
|---|---|---|---|---|
| poc | PoC の稼働と試験を兼ねる単一の環境 | ap-northeast-1（東京） | poc | kokko333 |

## 設定値の配置

| 名前 | 用途 | 置き場 | 秘密情報 | 使う所 |
|---|---|---|---|---|
| PORT | BE のプロセスが待ち受けるポート | Terraform のコード | いいえ | be |
| CORS_ORIGIN | BE が許可する FE の配信元 | Terraform のコード | いいえ | be |
| DATABASE_PATH | SQLite のファイルを置く永続ディスク上のパス | Terraform のコード | いいえ | be |
| VITE_API_BASE_URL | FE のビルドで埋め込む BE の URL（出力 be_url の値） | Terraform のコード（出力 be_url） | いいえ | fe |
| AWS_REGION | リソースを置く AWS のリージョン | GitHub の変数 | いいえ | workflow |
| TF_STATE_BUCKET | Terraform の state のバケットの名前 | GitHub の secret | はい | workflow |
| AWS_PLAN_ROLE_ARN | CI の plan が OIDC で引き受ける IAM ロール | GitHub の secret | はい | workflow |
| AWS_APPLY_ROLE_ARN | CI の apply が OIDC で引き受ける IAM ロール | GitHub の secret（environment poc） | はい | workflow |

## デプロイ方式

| 対象 | 元のコミット | ビルド | 置き先 | 方式 | ロールバック |
|---|---|---|---|---|---|
| fe | 7-2 の固定先 | `npm ci` の後 `npm run build`（Vite。VITE_API_BASE_URL に出力 be_url を渡す） | RES-1（RES-2 で配信） | ビルドの成果物を RES-1 の S3 に同期し、RES-2 の CloudFront の配信を無効化する | 前に成功したデプロイの実行を再実行する |
| be | 7-2 の固定先 | x86_64 の runner で `npm ci` の後 `npm run build`（tsc で dist を作る） | RES-8 を経由して RES-3 | 配布物を RES-8 の S3 に置き、SSM で RES-3 の `/opt/app/releases/<コミット>/` に展開し、`/opt/app/current` を向け替えて systemd のユニット app を再起動する | 前に成功したデプロイの実行を再実行する |

## 疎通の確認

| 確認 | URL の出力 | パス | 期待する応答 |
|---|---|---|---|
| ヘルスチェック | be_url | `/health` | 200、本文 `{"status":"ok"}` |
| 代表画面 | fe_url | `/` | 200、FE の HTML（タスク一覧の画面） |
| 代表 API | be_url | `/todos`（API-1） | 200、Todo の配列 |
