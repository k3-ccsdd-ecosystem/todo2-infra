# GATE-9: 可観測性承認

## 対象

| 成果物 | パス | コミット |
|---|---|---|
| 運用設計書 | `docs/09-observability/operations.md` | 5416e65b7b050bb8a3687d9f18688ac41084e8b8 |
| SLI 定義 | `docs/09-observability/sli.md` | 5416e65b7b050bb8a3687d9f18688ac41084e8b8 |
| アラート一覧 | `docs/09-observability/alerts.md` | 5416e65b7b050bb8a3687d9f18688ac41084e8b8 |
| 計装の依頼の一覧 | `docs/09-observability/requests.md` | 5416e65b7b050bb8a3687d9f18688ac41084e8b8 |
| Runbook | `docs/09-observability/runbook.md` | 5416e65b7b050bb8a3687d9f18688ac41084e8b8 |
| 発報試験結果 | `docs/09-observability/alert-tests.md` | 5416e65b7b050bb8a3687d9f18688ac41084e8b8 |

## 機械チェック結果

- 実行日時: 2026-12-18T03:17:36.875Z
- ツール: gate-checker 0.1.0
- 結果: 合格
- 生データ: `gates/gate-9.result.json`

| 検査 | 結果 | 指摘 |
|---|---|---|
| 前の段階 | 合格 | なし |
| 7-2 入力記録 | 合格 | なし |
| 9-1 運用設計書 | 合格 | なし |
| 9-2 SLI 定義 | 合格 | なし |
| 9-3 アラート一覧 | 合格 | なし |
| 9-4 計装の依頼の一覧 | 合格 | なし |
| 9-7 Runbook | 合格 | なし |
| 9-7 発報試験結果 | 合格 | なし |
| ID の形式 | 合格 | なし |
| ID の重複 | 合格 | なし |
| ID 参照の解決 | 合格 | なし |
| 全非機能要件に区分 | 合格 | なし |
| 全目標値に SLI | 合格 | なし |
| 全 SLI にアラート | 合格 | なし |
| 全アラートに Runbook | 合格 | なし |
| 全アラートに発報試験 | 合格 | なし |

### AI レビューの所見

- 重大度: 低
- 場所: `docs/09-observability/sli.md:51`（SLI-2 の根拠の欄）
- 反する規則か入力か次の段階への影響: 規則には反しない。次の段階・製品の振る舞いへの影響はない。stage-09.md の決まりは、目標値の無い SLI の根拠を `（運用設計）<節>` で書くとし、指す節が 9-1 運用設計書に実在すればよい
- 場所で確かめた事実: SLI-2（停止の検知）の根拠が `（運用設計）通知の受け方` で、参照先の `## 通知の受け方` の節は `docs/09-observability/operations.md:23` に実在する。停止の検知という SLI の性質に対し、節が「通知の受け方」になっている。どの節を指すかは設計者の判断の範囲で、変更は必須ではない

高・中の所見はなし。機械チェックの合格に加え、reviewer が構成規約の監視の決まり（`aggregation_window`／`event_timer`／`PER_CONDITION`、件数の `filter(count(*), …)`、`NrMTDConsumption` の `latest`、ライセンスキーの SSM からの読み方、起動の引数 `--import newrelic/esm-loader.mjs -r newrelic`、`sensitive` 変数と provider の認証値の不記載、`lifecycle { ignore_changes = [ami] }`、AWS に送る文字列の ASCII）を満たすこと、全 NFR（32 件）が SLI 定義で区分されること、全 ALT に Runbook と合格の発報試験があることを確かめた。

## 人の判定

- 判定: Go
- 判定者: kokko333
- 日付: 2026-12-18
- 条件: なし
- 理由: PoC の動作確認として、段階 9（可観測性導入）の判定を通す。機械チェックは合格（検査 16、不合格 0、警告 0）。AI レビューの所見は重大度 低 の 1 件（SLI-2 の根拠の参照先）で、是正は要らない。発報試験は全アラート（ALT-1、ALT-2、ALT-3）で通知を受け、しきい値を戻した後の値と開いているイシューが無いことを New Relic の画面で確かめた。判定者 kokko333 が 2026-12-15 に事前に承認した範囲の判定を、Claude の Fable セッションが代わって渡した。

## 引き渡し物

| 引き渡し物 | パス | 受け取る段階 |
|---|---|---|
| 運用設計書 | `docs/09-observability/operations.md` | 段階 12（リリース計画の運用の体制） |
| SLI 定義 | `docs/09-observability/sli.md` | 段階 10（負荷試験で計測する SLI） |
| アラート一覧 | `docs/09-observability/alerts.md` | 段階 10、段階 11（脅威への対策の検知） |
| Runbook | `docs/09-observability/runbook.md` | 段階 12 |
| 発報試験結果 | `docs/09-observability/alert-tests.md` | 段階 12 |
| IaC コード（監視の設定） | `observability/` | 段階 10（ダッシュボードでの実測） |
