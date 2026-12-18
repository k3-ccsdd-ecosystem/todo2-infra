# GATE-10: 試験完了

## 対象

| 成果物 | パス | コミット |
|---|---|---|
| 入力記録（段階 10） | `docs/10-system-test/inputs.md` | 174c884529024b0cca7cff4b79c9efe71c15eb05 |
| 外部結合試験シナリオ | `docs/10-system-test/integration.md` | 174c884529024b0cca7cff4b79c9efe71c15eb05 |
| 外部結合試験のスクリプト | `docs/10-system-test/integration.js` | 174c884529024b0cca7cff4b79c9efe71c15eb05 |
| 負荷試験シナリオ | `docs/10-system-test/load.md` | 174c884529024b0cca7cff4b79c9efe71c15eb05 |
| 負荷試験のスクリプト | `docs/10-system-test/load/TST-5.js` | 174c884529024b0cca7cff4b79c9efe71c15eb05 |
| 外部結合試験結果 | `docs/10-system-test/integration-results.md` | 174c884529024b0cca7cff4b79c9efe71c15eb05 |
| 負荷試験結果 | `docs/10-system-test/load-results.md` | 174c884529024b0cca7cff4b79c9efe71c15eb05 |

## 機械チェック結果

- 実行日時: 2026-12-18T04:04:09.573Z
- ツール: gate-checker 0.1.0
- 結果: 不合格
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
| 10-6 不具合の一覧 | 不合格 | `docs/10-system-test/defects.md` がありません（`file.missing`） |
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
| 解消の行の結果が合格 | 不合格 | `docs/10-system-test/defects.md` が無いため範囲「resolved」を決められません（`scope.unresolved`） |
| 外部結合試験の受け入れ条件が、そのストーリーのもの | 合格 | なし |
| 負荷試験の SLI が要件の SLI | 合格 | なし |

### AI レビューの所見

- 重大度: 高
  - 場所: `docs/10-system-test/defects.md`（ファイル全体。未作成）
  - 反する規則・入力・次段階への影響: 段階の文書（`.ccsdd/docs/reference/process/stages/stage-10.md` の「入力と成果物」）で 10-6 の成果物。10-7 判定の入力であり、段階 12 への引き渡し物。無いと GATE-10 の判定材料がそろわない
  - 場所で確かめた事実: `git ls-files docs/10-system-test` の一覧と直近のコミット（`174c884` まで）に `defects.md` が無く、10-5 までの成果物のみが存在する。10-6（不具合の起票と再試験）が未実施

## 人の判定

- 判定: {{Go / 条件付き Go / 保留 / No-Go}}
- 判定者: {{GitHub アカウント}}
- 日付: {{YYYY-MM-DD}}
- 条件: {{条件付き Go の条件、なければ「なし」}}
- 理由: {{判定の理由}}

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
