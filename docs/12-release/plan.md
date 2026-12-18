# リリース計画: 個人用 ToDo アプリ

## 参照元

- `docs/07-nfr/inputs.md`
- `docs/10-system-test/inputs.md`
- `docs/08-infra/architecture.md`
- `docs/08-infra/environments.md`
- `docs/08-infra/deploy.md`
- `docs/08-infra/operation.md`
- `docs/09-observability/sli.md`
- `docs/11-security-cost/evaluation.md`
- （入力）2-4 MVP スライス

## 範囲

| 項目 | 値 | 出所 |
|---|---|---|
| 環境 | poc | 8-2 環境とデプロイ方式 |
| fe | 41e19552aecbec1441395577fc8a28784bcfb31b | （入力）6-3 接続済み FE |
| be | ee0848b87e2ad031c1d866e4ad829e095fb50a6c | （入力）5-7 実行環境要件 |
| ストーリー | US-1、US-2、US-3、US-4 | （入力）2-4 MVP スライス |

## 日程

| 項目 | 予定 | 出所 |
|---|---|---|
| リリース日 | 2026-12-18 | 所有者 kokko333（2026-12-18） |
| 次の見直し | 2027-03-18 | 11-8 評価レポート |

## 手順

| 順 | 操作 | 行う人 | workflow | 入力 | job |
|---|---|---|---|---|---|
| 1 | 起動 | 所有者 | `.github/workflows/deploy.yml` | environment=poc | — |
| 2 | 承認 | 所有者 | `.github/workflows/deploy.yml` | — | deploy-fe |
| 3 | 承認 | 所有者 | `.github/workflows/deploy.yml` | — | deploy-be |
| 4 | 疎通 | 所有者 | `.github/workflows/deploy.yml` | — | smoke |
| 5 | 記録 | Claude | — | — | — |

## ロールバック

| 手段 | 戻し先 | 実行の URL | fe | be | 使う条件 |
|---|---|---|---|---|---|
| デプロイの再実行 | 8-8 の稼働記録のデプロイ | https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/49551993695 | 41e19552aecbec1441395577fc8a28784bcfb31b | ee0848b87e2ad031c1d866e4ad829e095fb50a6c | リリースのデプロイか疎通が不合格のとき。2027-01-14まで |
| 前の版に戻す | 7-2 の入力記録の更新履歴 | — | c09fcc75b1f565297aa33cad75fa0fd7e30454ae | 5e6ef1f08f25cd5c966f6d71c70baf2d415d2fb0 | リリースした版の不具合で、前の版に戻すと所有者が決めたとき |

## 告知

なし（利用者は所有者 1 人で、PoC の動作確認のため）

## 判定基準

| 基準 | 出所 | 確かめる人 |
|---|---|---|
| 段階 1〜11 の判定が承認 | gates.md の段階 12 の完了条件 | gate-checker |
| 計画に未決定が無い | gates.md の段階 12 の完了条件 | gate-checker |
| 範囲が 7-2 の固定先 | gates.md の段階 12 の完了条件 | gate-checker |
| 手順とデプロイの workflow の整合 | gates.md の段階 12 の完了条件 | gate-checker |
| 残るリスクを受け入れてリリースする | 11-8 評価レポート | 判定者 |

## 残るリスク

| 脅威 | 判断 | 残存リスク |
|---|---|---|
| THR-1 | 受容 | 大量要求を絞り込めず、配信とコストの急増が残る（NFR-25 の予算の通知で気づく） |
| THR-2 | 受容 | prefix list を通る大量要求が単一の EC2 に届く過負荷が残る（アラートで検知） |
| THR-3 | 受容 | 侵害時に任意の宛先へのデータ持ち出しが残る |
| THR-4 | 受容 | 鍵の管理・失効を所有者が制御できない点が残る |
| THR-5 | 受容 | 鍵の管理・失効を所有者が制御できない点が残る |
| THR-6 | 受容 | 所有者の GitHub アカウントや OIDC の信頼設定が侵害された場合が残る（運用で管理） |
| THR-7 | 受容 | AWS ネットワーク内の公開経路での傍受が残る |
| THR-8 | 受容 | AWS ネットワーク内の公開経路での改ざんが残る |
