# コスト見積: 個人用 ToDo アプリ

## 参照元

- `docs/08-infra/architecture.md`
- `docs/07-nfr/requirements.md`
- `docs/10-system-test/load-results.md`
- `docs/11-security-cost/countermeasures.md`

## 単価

| サービス | 項目 | 単位 | 単価（USD） | 出所 | 取得日 |
|---|---|---|---|---|---|
| AmazonEC2 | On Demand Linux t3a.micro Instance Hour | Hrs | 0.0122 | https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonEC2/current/ap-northeast-1/index.csv（版 20261217231544） | 2026-12-18 |
| AmazonEC2 | General Purpose (gp3) provisioned storage - Asia Pacific (Tokyo) | GB-Mo | 0.096 | https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonEC2/current/ap-northeast-1/index.csv（版 20261217231544） | 2026-12-18 |
| AmazonVPC | In-use public IPv4 address per hour | Hrs | 0.005 | https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonVPC/current/ap-northeast-1/index.csv（版 20261214171413） | 2026-12-18 |
| AmazonS3 | first 50 TB / month of storage used | GB-Mo | 0.025 | https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonS3/current/ap-northeast-1/index.csv（版 20261214230727） | 2026-12-18 |
| AmazonS3 | 1,000 PUT, COPY, POST, or LIST requests（Tier1） | Requests | 0.0000047 | https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonS3/current/ap-northeast-1/index.csv（版 20261214230727） | 2026-12-18 |
| AmazonS3 | 10,000 GET and all other requests（Tier2） | Requests | 0.00000037 | https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonS3/current/ap-northeast-1/index.csv（版 20261214230727） | 2026-12-18 |
| AmazonCloudFront | first 10 TB / month data transfer out（Japan） | GB | 0.114 | https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonCloudFront/current/aws-other/index.csv（版 20261019150500） | 2026-12-18 |
| AmazonCloudFront | 10,000 HTTPS Requests（Japan、Tier2） | Requests | 0.0000012 | https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonCloudFront/current/aws-other/index.csv（版 20261019150500） | 2026-12-18 |

## 前提

| 項目 | 値 | 決めた人 | 日付 |
|---|---|---|---|
| FE の配信元（RES-1）の S3 の月間保存容量 | 0.01 GB | kokko333 | 2026-12-18 |
| FE の S3（RES-1）の月間リクエスト数（OAC の読み取り） | 1,000 回 | kokko333 | 2026-12-18 |
| FE の配信（RES-2）の CloudFront の月間データ転送（アウト）量 | 1 GB | kokko333 | 2026-12-18 |
| FE の配信（RES-2）の CloudFront の月間リクエスト数 | 10,000 回 | kokko333 | 2026-12-18 |
| BE の配信（RES-7）の CloudFront の月間データ転送（アウト）量 | 1 GB | kokko333 | 2026-12-18 |
| BE の配信（RES-7）の CloudFront の月間リクエスト数 | 60,000 回 | kokko333 | 2026-12-18 |
| BE の配布物（RES-8）の S3 の月間保存容量 | 0.1 GB | kokko333 | 2026-12-18 |
| BE の配布物（RES-8）の S3 の月間リクエスト数（デプロイの書き込みと取得） | 1,000 回 | kokko333 | 2026-12-18 |
| FE・BE の CloudFront に WAF（THR-1・THR-2 の案 2）を付けるときの月間リクエスト処理数 | 70,000 回 | kokko333 | 2026-12-18 |
| RES-1・RES-8 を KMS（THR-4・THR-5 の案 2）にするときの KMS の月間リクエスト数 | 2,000 回 | kokko333 | 2026-12-18 |
| New Relic の月間データ取り込み量 | 1 GB | kokko333 | 2026-12-18 |

## 見積

| リソース | 課金の項目 | 使用量 | 使用量の出所 | 単価 | 月額（USD） | 負荷試験の実測 |
|---|---|---|---|---|---|---|
| RES-1 | S3 標準保存（最初の 50 TB） | 0.01 GB | 前提 | 0.025 USD/GB-Mo | 0.00 | — |
| RES-1 | S3 リクエスト（GET、OAC の読み取り、Tier2） | 1,000 回 | 前提 | 0.00000037 USD/Request | 0.00 | — |
| RES-2 | CloudFront データ転送（アウト、インターネット、日本、最初の 10 TB） | 1 GB | 前提 | 0.114 USD/GB | 0.11 | — |
| RES-2 | CloudFront HTTPS リクエスト（日本、Tier2） | 10,000 回 | 前提 | 0.0000012 USD/Request | 0.01 | — |
| RES-3 | EC2 インスタンス（t3a.micro、OnDemand、Linux） | 730 時間 | 構成（modules/backend/variables.tf の instance_type=t3a.micro、730 時間） | 0.0122 USD/Hrs | 8.91 | CPU 使用率 0.0039、物理メモリ 136.62 MB |
| RES-3 | ルートボリューム（EBS gp3） | 8 GiB | 構成（modules/backend/main.tf の root_block_device。Amazon Linux 2023 x86_64 の既定のルート 8 GiB） | 0.096 USD/GB-Mo | 0.77 | — |
| RES-3 | 公開 IPv4 アドレス（In-use、1 個） | 730 時間 | 構成（modules/backend/main.tf の associate_public_ip_address=true、730 時間） | 0.005 USD/Hrs | 3.65 | — |
| RES-4 | データの永続ディスク（EBS gp3） | 8 GiB | 構成（modules/backend/variables.tf の data_volume_size=8） | 0.096 USD/GB-Mo | 0.77 | — |
| RES-5 | IAM ロール / インスタンスプロファイル | — | 構成（modules/backend/main.tf） | — | 0.00 | — |
| RES-6 | セキュリティグループ | — | 構成（modules/backend/main.tf） | — | 0.00 | — |
| RES-7 | CloudFront データ転送（アウト、インターネット、日本、最初の 10 TB） | 1 GB | 前提 | 0.114 USD/GB | 0.11 | — |
| RES-7 | CloudFront HTTPS リクエスト（日本、Tier2） | 60,000 回 | 前提 | 0.0000012 USD/Request | 0.07 | — |
| RES-8 | S3 標準保存（最初の 50 TB） | 0.1 GB | 前提 | 0.025 USD/GB-Mo | 0.00 | — |
| RES-8 | S3 リクエスト（PUT・GET、デプロイ、Tier1） | 1,000 回 | 前提 | 0.0000047 USD/Request（Tier1） | 0.00 | — |

## 予算との比較

| 上限 | 出所 | 見積の合計 | 判定 |
|---|---|---|---|
| 15 USD | NFR-24 | 14.40 USD（構成の確定分 14.10 + 従量（CloudFront の RES-2・RES-7）0.30。S3 の従量（RES-1・RES-8）は各 0.01 USD 未満で 0.00。見積の表の月額の行の和と一致） | 以内 |
| 100 GB/月（New Relic の無料のデータ取り込み量。出所 New Relic 公式ドキュメント Data ingest: Billing and rules） | NFR-26 | 1 GB/月（前提の New Relic の月間データ取り込み量。直近 30 日の実測は 0.111 GB） | 以内 |

## 予算アラート

| 予算アラート | 根拠 | 対象 | 上限 | 通知の条件 | 置き場 |
|---|---|---|---|---|---|
| 月次予算アラート（todo2-monthly） | NFR-25 | アカウント全体（月次の COST） | 15 USD（NFR-24 の上限。bootstrap の変数 budget_limit_usd で設定） | 実績が上限の 80%・100% を超えたとき、および予測が上限の 100% を超えたときにメールで通知 | bootstrap/budget.tf |
