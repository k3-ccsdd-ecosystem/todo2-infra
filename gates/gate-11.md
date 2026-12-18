# GATE-11: 評価承認

## 対象

| 成果物 | パス | コミット |
|---|---|---|
| 11-1 脅威一覧 | `docs/11-security-cost/threats.md` | 1b15ae21cea450df7edd6b1e0dc0c0c8ec84c0f8 |
| 11-2 対策一覧 | `docs/11-security-cost/countermeasures.md` | 1b15ae21cea450df7edd6b1e0dc0c0c8ec84c0f8 |
| 11-3 コスト見積 | `docs/11-security-cost/cost.md` | 1b15ae21cea450df7edd6b1e0dc0c0c8ec84c0f8 |
| 11-4 判断記録 | `docs/11-security-cost/decisions.md` | 1b15ae21cea450df7edd6b1e0dc0c0c8ec84c0f8 |
| 11-4 脆弱性スキャンの除外 | `.trivyignore.yaml` | 1b15ae21cea450df7edd6b1e0dc0c0c8ec84c0f8 |
| 11-5 依頼の一覧 | `docs/11-security-cost/requests.md` | 1b15ae21cea450df7edd6b1e0dc0c0c8ec84c0f8 |
| 11-6 対策のモジュール | `controls/` | 1b15ae21cea450df7edd6b1e0dc0c0c8ec84c0f8 |
| 11-7 再試験結果 | `docs/11-security-cost/retest.md` | 1b15ae21cea450df7edd6b1e0dc0c0c8ec84c0f8 |
| 11-8 評価レポート | `docs/11-security-cost/evaluation.md` | 1b15ae21cea450df7edd6b1e0dc0c0c8ec84c0f8 |

## 機械チェック結果

- 実行日時: 2026-12-18T08:11:51.550Z
- ツール: gate-checker 0.1.0
- 結果: 不合格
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
| 全コスト上限に比較 | 不合格 | `NFR-26` が `docs/11-security-cost/cost.md` の列「出所」か「根拠」で参照されていない（`docs/07-nfr/requirements.md:83`）。`NFR-26` は「New Relic を無料枠内で使うこと」でコスト上限の節の要件だが、見積の「予算との比較」「予算アラート」のどちらにも出所・根拠として現れない |
| 全脅威に判断 | 合格 | なし |
| 全シナリオに再試験 | 合格 | なし |
| 全脅威がレポートにある | 合格 | なし |

### AI レビューの所見

| 重大度 | 場所 | 反する規則・入力・次段階への影響 | 場所で確かめた事実 |
|---|---|---|---|
| 中 | `docs/11-security-cost/cost.md:61`、`docs/11-security-cost/evaluation.md:28,30,32,33,34` | `documents.md`「人が読める体裁」の事実と計算の整合。段階 12 のリリース計画が評価レポートのコストを判定基準に使う | 見積の表（`docs/11-security-cost/cost.md:42-55`）の月額を合計すると `0.00+0.00+0.11+0.01+8.91+0.77+3.65+0.77+0.00+0.00+0.11+0.07+0.00+0.00 = 14.40` だが、予算との比較（`cost.md:61`）は `14.41 USD（構成の確定分 14.10 + 従量（CloudFront の RES-2・RES-7）0.30…）` と書く。内訳も `14.10 + 0.30 = 14.40` で、記載の `14.41` と自己矛盾する。`evaluation.md:28,30`（見積の合計・総額 `14.41`）、`:33`（同じ期間の見積 `8.53`）、`:34`（差 `-6.20`）にこの `14.41` が伝播している |
| 中 | `docs/11-security-cost/threats.md:62-71, 75-133` | テンプレート（`.ccsdd/templates/infra/11-security-cost/threats.md` の手引き）「データフローは 5-1 と 8-2 から起こす」「要素とデータフローごとに検討の行を 1 行ずつ」。stage-11.md L174「監視の送り先も要素にする」。脅威の網羅（監視データが境界を越える情報漏えいの検討が落ちる） | データフロー図に `BEHOST -. 監視データ .-> NEWRELIC`（BE の実行ホストから New Relic へ、AWS の境界から監視の SaaS の境界を越える）があるが、「データフロー」表にこのフローの行が無く、「検討」表にも監視データのフローの T/I/D の行が無い。New Relic は外部実体として S・R だけが検討されている |
| 低 | `docs/11-security-cost/threats.md:140` | 観点「脅威の『既存の対策』の `NFR`・`RES` がその脅威を実際に減らすものか」 | THR-2（攻撃者の大量・不正な要求で単一 EC2 を過負荷にする D）の「既存の対策」に `RES-6、NFR-32` を挙げる。`NFR-32`（`docs/07-nfr/requirements.md:20`）は「負荷試験は、稼働環境に掛ける負荷を同時数 1 かつ時間 60 秒かつ総リクエスト数 300 の上限内に収めること」で、試験のやり方の制約であり、攻撃者の大量要求を減らす対策ではない |
| 低 | `.trivyignore.yaml:5,10,15,20,25` | `docs/11-security-cost/decisions.md:13-20` の「決めた人」と表現が食い違う | `.trivyignore.yaml` の各 `statement` は `決めた人 kokko333（事前承認の範囲で代行）` と書くが、`decisions.md` の判断表の「決めた人」はいずれも `kokko333`（注記なし）。同じ人だが表現が異なる |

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
