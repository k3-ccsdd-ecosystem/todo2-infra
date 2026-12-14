# GATE-8: 構築完了

## 対象

| 成果物 | パス | コミット |
|---|---|---|
| 8-1 構成図とリソース一覧 | `docs/08-infra/architecture.md` | 4449e35f71a6f93169606743ff006d4165499db3 |
| 8-2 環境とデプロイ方式 | `docs/08-infra/environments.md` | 4449e35f71a6f93169606743ff006d4165499db3 |
| 8-3 依頼の一覧 | `docs/08-infra/requests.md` | 4449e35f71a6f93169606743ff006d4165499db3 |
| 8-5 連携の確認記録 | `docs/08-infra/pipeline.md` | 4449e35f71a6f93169606743ff006d4165499db3 |
| 8-7 デプロイ手順 | `docs/08-infra/deploy.md` | 4449e35f71a6f93169606743ff006d4165499db3 |
| 8-8 稼働記録 | `docs/08-infra/operation.md` | 4449e35f71a6f93169606743ff006d4165499db3 |
| 8-6 IaC コード（環境） | `envs/` | 4449e35f71a6f93169606743ff006d4165499db3 |
| 8-6 IaC コード（モジュール） | `modules/` | 4449e35f71a6f93169606743ff006d4165499db3 |

## 機械チェック結果

- 実行日時: 2026-12-14T16:42:06.910Z
- ツール: gate-checker 0.1.0
- 結果: 合格
- 生データ: `gates/gate-8.result.json`

| 検査 | 結果 | 指摘 |
|---|---|---|
| 7-2 入力記録 | 合格 | なし |
| 8-1 構成図とリソース一覧 | 合格 | なし |
| 8-2 環境とデプロイ方式 | 合格 | なし |
| 8-3 依頼の一覧 | 合格 | なし |
| 8-5 連携の確認記録 | 合格 | なし |
| 8-7 デプロイ手順 | 合格 | なし |
| 8-8 稼働記録 | 合格 | なし |
| ID の形式 | 合格 | なし |
| ID の重複 | 合格 | なし |
| ID 参照の解決 | 合格 | なし |
| 全リソースが構成図にある | 合格 | なし |
| 構成図のリソースが一覧にある | 合格 | なし |
| 全非機能要件に対応 | 合格 | なし |

### AI レビューの所見

- 重大度: 低
  - 場所: `docs/08-infra/requests.md:12`、`docs/08-infra/environments.md:33`、`modules/backend/user_data.sh.tftpl:48`
  - 反する入力・次段階への影響: 取り出した 5-7 実行環境要件（`.ccsdd/inputs/07/todo2-be/docs/05-backend/runtime-requirements.md:14`）の「ランタイム」の記述と、infra の成果物・コードが前提にする BE の起動方法が一致していない。文書の追跡性の問題で、BE が実際に起動するかには影響しない（下記の確かめた事実のとおり）
  - 確かめた事実: 取り出した 5-7 本文は「TypeScript 5.9 を型の除去で直接実行する（起動は `node src/server.ts`）」と書き、`dist` を作るビルドや `node dist/server.js` の記述を持たない。一方で `user_data.sh.tftpl:48` は `ExecStart=/usr/bin/node dist/server.js`、`environments.md:33` のビルドは「tsc で dist を作る」、`requests.md:12` は「`dist` を作るビルド（`tsconfig.build.json` の `outDir` が `dist`）は 5-7 固定先にある」と書く。7-2 の入力記録が be で固定した取り出し先には `runtime-requirements.md` と `sequences.md` の 2 ファイルだけがあり、`requests.md` が根拠に挙げる `tsconfig.build.json`・`src/server.ts`・`src/routes/health.ts` は取り出し先に無いため、取り出した入力だけでは照合できない。ただし 8-8 稼働記録（`operation.md:25`、`operation.md:27`）の疎通で、ヘルスチェック `be_url` の `/health` が `200`・`{"status":"ok"}`、代表 API `be_url` の `/todos` が `200` を返して合格しており、`node dist/server.js` での BE の起動と動作は実環境で確かめられている
- 重大度: 低
  - 場所: `envs/poc/provider.tf:6`、`envs/poc/main.tf:3`
  - 反する規則: 構成規約（ルートの `CLAUDE.md`、「`default_tags` に、タグ `Project`（製品名）」）。判定・次段階・振る舞いには影響しない
  - 確かめた事実: `provider.tf:6` は `Project = local.name_prefix`、`main.tf:3` は `name_prefix = "todo2"`。成果物の見出しの製品名は「個人用 ToDo アプリ」で、`Project` タグに入る値はリソースの接頭辞の `todo2` であり製品名そのものではない

## 人の判定

- 判定: Go
- 判定者: kokko333
- 日付: 2026-12-15
- 条件: なし
- 理由: 機械チェックの合格、AI レビューの所見（重大度 低の 2 件。判定と振る舞いに影響しない）、稼働環境の疎通の確認 3 行の合格にもとづく。代表画面はブラウザでの目視ではなく、HTTP の応答（200 と FE の HTML）で確かめた。判定者 kokko333 が事前に承認した範囲（PoC の判定の代行。2026-12-14 に代行で渡すことを指示）の判定を、Claude の Fable セッションが判定者に代わって渡した

## 引き渡し物

| 引き渡し物 | パス | 受け取る段階 |
|---|---|---|
| 構成図とリソース一覧 | `docs/08-infra/architecture.md` | 段階 9（SLI と監視の対象）、段階 11（脅威モデリング、コスト見積） |
| 環境とデプロイ方式 | `docs/08-infra/environments.md` | 段階 9、段階 12 |
| デプロイ手順 | `docs/08-infra/deploy.md` | 段階 12（リリース計画） |
| 稼働記録（稼働環境の URL、デプロイしたコミット） | `docs/08-infra/operation.md` | 段階 10（試験対象の固定） |
| IaC コード（環境） | `envs/` | 段階 9（監視を IaC で足す） |
| IaC コード（モジュール） | `modules/` | 段階 9（監視を IaC で足す） |
