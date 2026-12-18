# 負荷試験シナリオ: 個人用 ToDo アプリ

## 参照元

- `docs/10-system-test/inputs.md`
- `docs/07-nfr/requirements.md`
- `docs/09-observability/sli.md`
- （入力）4-5 openapi.yaml
- （入力）1-6 制約一覧

## 上限

| 項目 | 上限 | 出所 |
|---|---|---|
| 同時数 | 1 VU | NFR-32 |
| 時間 | 60 秒 | NFR-32 |
| 総リクエスト数 | 300 回 | NFR-32 |

## シナリオ

| ID | 要件 | SLI | 操作 | 負荷 | 計測の NRQL | 件数の NRQL | 合格の条件 |
|---|---|---|---|---|---|---|---|
| TST-5 | NFR-1 | SLI-1 | API-1 | shared-iterations、反復 250、maxDuration 55 秒 + gracefulStop 5 秒（計 60 秒）、1 VU | `SELECT max(duration) FROM Transaction WHERE appName = 'todo2-backend-poc' AND request.method = 'GET' AND request.uri = '/todos'` | `SELECT count(*) FROM Transaction WHERE appName = 'todo2-backend-poc' AND request.method = 'GET' AND request.uri = '/todos'` | `<= 1` |

## リソース使用量

| 項目 | 計測の NRQL |
|---|---|
| BE のプロセスの CPU 使用率 | `SELECT max(apm.service.cpu.usertime.utilization) FROM Metric WHERE appName = 'todo2-backend-poc'` |
| BE のプロセスの物理メモリ | `SELECT max(apm.service.memory.physical) FROM Metric WHERE appName = 'todo2-backend-poc'` |
