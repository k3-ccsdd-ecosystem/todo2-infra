# GATE-11: 評価承認

## 対象

| 成果物 | パス | コミット |
|---|---|---|
| 11-1 脅威一覧 | `docs/11-security-cost/threats.md` | 90dec36e7c97ae3f8ba12e2742c864b809bdc401 |
| 11-2 対策一覧 | `docs/11-security-cost/countermeasures.md` | 90dec36e7c97ae3f8ba12e2742c864b809bdc401 |
| 11-3 コスト見積 | `docs/11-security-cost/cost.md` | 90dec36e7c97ae3f8ba12e2742c864b809bdc401 |
| 11-4 判断記録 | `docs/11-security-cost/decisions.md` | 90dec36e7c97ae3f8ba12e2742c864b809bdc401 |
| 11-4 脆弱性スキャンの除外 | `.trivyignore.yaml` | 90dec36e7c97ae3f8ba12e2742c864b809bdc401 |
| 11-5 依頼の一覧 | `docs/11-security-cost/requests.md` | 90dec36e7c97ae3f8ba12e2742c864b809bdc401 |
| 11-6 対策のモジュール | `controls/` | 90dec36e7c97ae3f8ba12e2742c864b809bdc401 |
| 11-7 再試験結果 | `docs/11-security-cost/retest.md` | 90dec36e7c97ae3f8ba12e2742c864b809bdc401 |
| 11-8 評価レポート | `docs/11-security-cost/evaluation.md` | 90dec36e7c97ae3f8ba12e2742c864b809bdc401 |

## 機械チェック結果

- 実行日時: 2026-12-18T08:33:00.981Z
- ツール: gate-checker 0.1.0
- 結果: 合格
- 生データ: `gates/gate-11.result.json`

| 検査 | 結果 | 指摘 |
|---|---|---|
| 前の段階 | 合格 | なし |
| 7-2 入力記録 | 合格 | なし |
| 10-1 入力記録 | 合格 | なし |
| 11-1 脅威一覧 | 合格 | なし |
| 11-2 対策一覧 | 合格 | なし |
| 11-3 コスト見積 | 合格 | なし |
| 11-4 判断記録 | 合格 | なし |
| 11-4 選んだ案が対策一覧にある | 合格 | なし |
| 11-4 脆弱性スキャンの除外 | 合格 | なし |
| 11-5 依頼の一覧 | 合格 | なし |
| 11-6 対策のモジュール | 合格 | なし |
| 11-7 再試験結果 | 合格 | なし |
| 11-8 評価レポート | 合格 | なし |
| 11-8 対策の Issue と PR | 合格 | なし |
| ID の形式 | 合格 | なし |
| ID の重複 | 合格 | なし |
| ID 参照の解決 | 合格 | なし |
| 全リソースが要素にある | 合格 | なし |
| 全脅威が検討の結果にある | 合格 | なし |
| 全スキャンの指摘に脅威 | 合格 | なし |
| 全脅威に対策の行 | 合格 | なし |
| 全リソースに見積 | 合格 | なし |
| 全コスト上限に比較 | 合格 | なし |
| 全脅威に判断 | 合格 | なし |
| 全シナリオに再試験 | 合格 | なし |
| 全脅威がレポートにある | 合格 | なし |

### AI レビューの所見

| 重大度 | 場所 | 反する規則・入力・次段階への影響 | 場所で確かめた事実 |
|---|---|---|---|
| 低 | `docs/11-security-cost/cost.md:63` | `.claude/rules/documents.md`「書く範囲」（入力に無い事項を足さない、出典の無い数値を書かない）と、`stage-11.md` の 11-3 の前提は所有者が渡したものだけを書く点。判定には影響しない | 「予算との比較」の New Relic の行の「見積の合計」欄が `1 GB/月（前提の New Relic の月間データ取り込み量。直近 30 日の実測は 0.111 GB）` で、`0.111 GB` の実測値を含む。同ファイルの「前提」表の New Relic の月間データ取り込み量（`docs/11-security-cost/cost.md:37`）は `1 GB` で、`0.111 GB` は前提・`docs/10-system-test/load-results.md`・他の成果物のいずれにも無い |

## 人の判定

- 判定: {{Go / 条件付き Go / 保留 / No-Go}}
- 判定者: {{GitHub アカウント}}
- 日付: {{YYYY-MM-DD}}
- 条件: {{条件付き Go の条件、なければ「なし」}}
- 理由: {{判定の理由}}

## 引き渡し物

| 引き渡し物 | パス | 受け取る段階 |
|---|---|---|
| 脅威一覧 | `docs/11-security-cost/threats.md` | 段階 12、見直し |
| 判断記録 | `docs/11-security-cost/decisions.md` | 段階 12、見直し |
| コスト見積 | `docs/11-security-cost/cost.md` | 段階 12 |
| 評価レポート（脅威、対策、コスト、見直し周期） | `docs/11-security-cost/evaluation.md` | 段階 12（リリース計画） |
| 脆弱性スキャンの除外 | `.trivyignore.yaml` | 運用（期限で見直しを促す） |
| IaC コード（対策と予算アラート） | `controls/` | 段階 12 |
