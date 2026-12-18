# 負荷試験結果: 個人用 ToDo アプリ

## 参照元

- `docs/10-system-test/load.md`
- `docs/10-system-test/inputs.md`

## 結果

| シナリオ | SLI | 実測値 | 合格の条件 | 件数 | k6 の参考の値 | 実行の URL | 結果 |
|---|---|---|---|---|---|---|---|
| TST-5 | SLI-1 | 0.002799129 | `<= 1` | 250 / 250 | 要求 250、失敗の割合 0、p95 110.645 ms、最大 192.787 ms | https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/50220496897 | 合格 |

## リソース使用量

| シナリオ | 項目 | 値 | 実行の URL |
|---|---|---|---|
| TST-5 | BE のプロセスの CPU 使用率 | 0.003903839737176895 | https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/50220496897 |
| TST-5 | BE のプロセスの物理メモリ | 136.62109375 | https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/50220496897 |

## 実行の履歴

| 実行の URL | シナリオ | 日時 | fe | be | 結果 |
|---|---|---|---|---|---|
| https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/50220496897 | TST-5 | 2026-12-18 03:53 | 41e19552aecbec1441395577fc8a28784bcfb31b | ee0848b87e2ad031c1d866e4ad829e095fb50a6c | 合格 |
