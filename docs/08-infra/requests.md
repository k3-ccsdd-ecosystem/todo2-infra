# 依頼の一覧: 個人用 ToDo アプリ

## 参照元

- `docs/08-infra/architecture.md`
- `docs/08-infra/environments.md`
- （入力）5-7 実行環境要件
- （入力）6-3 接続済み FE

## 依頼

なし（8-1・8-2 の構成が要する be と fe の変更は、7-2 の固定先で既に満たしているため。ヘルスチェック `/health`（`{"status":"ok"}` を返し、データベースの応答も確かめる）と graceful shutdown（SIGTERM・SIGINT でサーバとデータベースを閉じる）は be の 5-7 固定先の `src/routes/health.ts`・`src/server.ts` にあり、設定値の外部化 PORT・CORS_ORIGIN・DATABASE_PATH は 5-7 実行環境要件にあり、`dist` を作るビルド（`tsconfig.build.json` の `outDir` が `dist`）は 5-7 固定先にあり、FE の BE の URL の外部化 VITE_API_BASE_URL は fe の 6-3 固定先の `src/config.ts`・`src/env.d.ts` にある。構造化ログと監視は 7-3 の NFR-22 が段階 9 に送るため、この段階で依頼しない）
