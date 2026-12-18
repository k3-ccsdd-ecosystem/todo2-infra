# GATE-10: 試験完了

## 対象

| 成果物 | パス | コミット |
|---|---|---|
| 入力記録（段階 10） | `docs/10-system-test/inputs.md` | b66f66a9b1eacb464ff7bd2074329f19a0404b3d |
| 外部結合試験シナリオ | `docs/10-system-test/integration.md` | b66f66a9b1eacb464ff7bd2074329f19a0404b3d |
| 外部結合試験のスクリプト | `docs/10-system-test/integration.js` | b66f66a9b1eacb464ff7bd2074329f19a0404b3d |
| 負荷試験シナリオ | `docs/10-system-test/load.md` | b66f66a9b1eacb464ff7bd2074329f19a0404b3d |
| 負荷試験のスクリプト | `docs/10-system-test/load/TST-5.js` | b66f66a9b1eacb464ff7bd2074329f19a0404b3d |
| 外部結合試験結果 | `docs/10-system-test/integration-results.md` | b66f66a9b1eacb464ff7bd2074329f19a0404b3d |
| 負荷試験結果 | `docs/10-system-test/load-results.md` | b66f66a9b1eacb464ff7bd2074329f19a0404b3d |
| 不具合の一覧 | `docs/10-system-test/defects.md` | b66f66a9b1eacb464ff7bd2074329f19a0404b3d |

## 機械チェック結果

- 実行日時: 2026-12-18T04:15:01.958Z
- ツール: gate-checker 0.1.0
- 結果: 合格
- 生データ: `gates/gate-10.result.json`

| 検査 | 結果 | 指摘 |
|---|---|---|
| 前の段階 | 合格 | なし |
| 10-1 試験の対象（8-8 のデプロイと 10-1 の固定先） | 合格 | なし |
| 10-1 入力記録 | 合格 | なし |
| 10-2 外部結合試験シナリオ | 合格 | なし |
| 10-3 負荷試験シナリオ | 合格 | なし |
| 10-4 外部結合試験結果 | 合格 | なし |
| 10-5 負荷試験結果 | 合格 | なし |
| 10-6 不具合の一覧 | 合格 | なし |
| ID の形式 | 合格 | なし |
| ID の重複 | 合格 | なし |
| ID 参照の解決 | 合格 | なし |
| 全 MVP ストーリーに外部結合試験 | 合格 | なし |
| 全性能目標に負荷試験 | 合格 | なし |
| 全外部結合試験シナリオに結果 | 合格 | なし |
| 全負荷試験シナリオに結果 | 合格 | なし |
| 外部結合試験の全不合格に不具合の行 | 合格 | なし |
| 負荷試験の全不合格に不具合の行 | 合格 | なし |
| 負荷試験の全未計測に不具合の行 | 合格 | なし |
| 解消の行の結果が合格 | 合格 | なし |
| 外部結合試験の受け入れ条件が、そのストーリーのもの | 合格 | なし |
| 負荷試験の SLI が要件の SLI | 合格 | なし |

### AI レビューの所見

- 重大度: 低
  - 場所: `docs/10-system-test/integration.js:89-94`
  - 反する規則・入力・次段階への影響: `docs/10-system-test/integration.md` の各シナリオの「確かめること」が「BE が FE_URL を CORS で許可する」と書くのに対し、スクリプトの判定がそれより緩く、文書とスクリプトの判定基準が一致しない（試験の厳密性。製品の CORS 設定 `CORS_ORIGIN` の検証に関わる。段階 10 の成果物の範囲内）
  - 場所で確かめた事実: CORS の check が `const allow = r.headers['Access-Control-Allow-Origin']; return allow === FE_URL || allow === '*';` となっており、`Access-Control-Allow-Origin: *` でも合格になる。BE の設定値は `CORS_ORIGIN`（特定オリジン）で、文書は `FE_URL` の許可を確かめると書いている

## 人の判定

- 判定: Go
- 判定者: kokko333
- 日付: 2026-12-18
- 条件: なし
- 理由: PoC の動作確認として、段階 10（実環境試験）の判定を通す。機械チェックは合格（検査 21、不合格 0）。AI レビューの所見は重大度 低 の 1 件（外部結合試験の CORS の確かめが `*` も合格にする）で、是正は要らない。外部結合試験（TST-1, TST-2, TST-3, TST-4）と負荷試験（TST-5）は全シナリオ合格で、不具合は無い。稼働環境の FE の URL をヘッドレスのブラウザで開き、代表画面（タスク名の入力欄と追加のボタン）が HTTP 200 で表示され、ページのエラーと失敗した要求が無いことを確かめた。判定者 kokko333 が 2026-12-15 に事前に承認した範囲の判定を、Claude の Fable セッションが代わって渡した。

## 引き渡し物

| 引き渡し物 | パス | 受け取る段階 |
|---|---|---|
| 入力記録（段階 10） | `docs/10-system-test/inputs.md` | 段階 11 |
| 外部結合試験シナリオ | `docs/10-system-test/integration.md` | 段階 11（対策の後の再試験） |
| 外部結合試験のスクリプト | `docs/10-system-test/integration.js` | 段階 11（対策の後の再試験） |
| 負荷試験シナリオ | `docs/10-system-test/load.md` | 段階 11（対策の後の再試験） |
| 負荷試験のスクリプト | `docs/10-system-test/load/` | 段階 11（対策の後の再試験） |
| 外部結合試験結果 | `docs/10-system-test/integration-results.md` | 段階 11 |
| 負荷試験結果（SLI の実測値、リソース使用量） | `docs/10-system-test/load-results.md` | 段階 11（コストの見積の実測使用量） |
| 不具合の一覧 | `docs/10-system-test/defects.md` | 段階 12 |
