# 構成図とリソース一覧: 個人用 ToDo アプリ

## 参照元

- `docs/07-nfr/requirements.md`
- `docs/07-nfr/inputs.md`
- （入力）5-7 実行環境要件
- （入力）5-1 シーケンス図・データフロー
- （入力）1-6 制約一覧

## 構成図

```mermaid
flowchart LR
    USER([利用者のブラウザ])
    USER -->|HTTPS 静的配信| RES-2[RES-2 FE の CloudFront 配信]
    USER -->|HTTPS API 呼び出し| RES-7[RES-7 BE の CloudFront 配信]
    RES-2 -->|OAC で取得| RES-1[(RES-1 FE 配信元の S3 バケット)]
    RES-7 -->|origin へ転送| RES-3[RES-3 BE の EC2 インスタンス]
    RES-3 -->|タスクの読み書き| RES-4[(RES-4 データ用 EBS ボリューム)]
    RES-5[RES-5 IAM ロール / インスタンスプロファイル] -. アタッチ .-> RES-3
    RES-6[RES-6 セキュリティグループ] -. 適用 .-> RES-3
    RES-8[(RES-8 BE 配布物の S3 バケット)] -. SSM で配布 .-> RES-3
```

## リソース一覧

| ID | リソース | 種類 | モジュール | 出所 |
|---|---|---|---|---|
| RES-1 | FE の静的ファイルの配信元 | S3 バケット（非公開・暗号化） | modules/frontend/ | NFR-16、NFR-13 |
| RES-2 | FE の HTTPS 配信 | CloudFront の配信（OAC） | modules/frontend/ | NFR-12、NFR-16 |
| RES-3 | BE の実行ホスト（Node.js 24 で BE を動かす） | EC2 のインスタンス | modules/backend/ | （入力）5-7 実行環境要件、NFR-5 |
| RES-4 | BE のデータの永続ディスク（SQLite のファイルを置く） | EBS ボリューム（暗号化） | modules/backend/ | NFR-8、NFR-13 |
| RES-5 | BE のインスタンスの権限（SSM と配布物の読み取り） | IAM ロール / インスタンスプロファイル | modules/backend/ | NFR-15 |
| RES-6 | BE のネットワークの入出力の制御 | セキュリティグループ | modules/backend/ | NFR-15、NFR-12 |
| RES-7 | BE の HTTPS 配信（HTTPS の終端） | CloudFront の配信 | modules/backend/ | NFR-12 |
| RES-8 | BE の配布物の置き場 | S3 バケット（暗号化） | modules/backend/ | （入力）5-7 実行環境要件、NFR-13 |

## 非機能要件との対応

| 非機能要件 | 対応 | 説明 |
|---|---|---|
| NFR-1 | RES-3 | 単一利用者向けに十分な性能の EC2 で BE を動かし、1 秒以内の応答を妨げない。 |
| NFR-2 | RES-3 | 単一のインスタンスで単一の同時接続を処理する。 |
| NFR-3 | RES-1、RES-2 | FE を静的配信にし、常時接続の仕組みを置かない。 |
| NFR-4 | 環境とデプロイ方式 | 稼働率の数値目標を定めず、単一の環境で運用する。 |
| NFR-5 | RES-3 | 単一の EC2 で BE を動かす。 |
| NFR-6 | 環境とデプロイ方式 | 冗長化と自動復旧を置かず、停止中の利用不可を許容する。 |
| NFR-7 | 環境とデプロイ方式 | 1 つの環境・単一テナントで運用する。 |
| NFR-8 | RES-4 | SQLite のファイルを EC2 と独立した EBS に置き、再起動・入れ替えでも保持する。 |
| NFR-9 | 環境とデプロイ方式 | バックアップの頻度と復旧時間の目標を定めない。 |
| NFR-10 | 段階 5（扱うデータがタスクのみで個人情報を含まない） | インフラに個人情報のための追加の保護を置かない。 |
| NFR-11 | 環境とデプロイ方式 | ToDo の業務データを置く全リソースを AWS の東京リージョンに置く。 |
| NFR-12 | RES-2、RES-7 | FE と BE を CloudFront 経由の HTTPS で配信し、HTTPS を終端する。 |
| NFR-13 | RES-1、RES-4、RES-8 | S3 と EBS の保存を暗号化する。 |
| NFR-14 | 段階 4（認証を設けず外部 IdP を使わない） | インフラに IdP を置かない。 |
| NFR-15 | RES-5、RES-6 | 管理を Systems Manager で行い、セキュリティグループで SSH の口を開けない。 |
| NFR-16 | RES-1、RES-2 | S3 を非公開にし、CloudFront の OAC からのみ読む。 |
| NFR-17 | 環境とデプロイ方式 | CI/CD は OIDC で IAM ロールを引き受け、長期の認証情報を使わない。 |
| NFR-18 | 環境とデプロイ方式 | 試験を兼ねる 1 つの環境で動作する。 |
| NFR-19 | 環境とデプロイ方式 | 東京リージョンで動作する。 |
| NFR-20 | 環境とデプロイ方式 | 所有者の承認の後に workflow がデプロイする。 |
| NFR-21 | 環境とデプロイ方式 | 単一の所有者が environment の承認者を務める。 |
| NFR-22 | 段階 9（監視とアラート） | 常時の監視と夜間の対応を前提にしない。 |
| NFR-23 | 環境とデプロイ方式 | bootstrap を除く全リソースを terraform destroy で削除できる。 |
| NFR-24 | 環境とデプロイ方式 | 小型の EC2 と CloudFront・S3 の無料枠を使う低コストの構成にする。 |
| NFR-25 | 環境とデプロイ方式 | bootstrap が月 15 USD の予算アラートを持つ。 |
| NFR-26 | 段階 9（New Relic を無料枠内で使う） | 監視の段階で無料枠内の使用を定める。 |
| NFR-27 | 段階 9（監視データの置き場を監視の段階で定める） | 監視データの New Relic のデータセンタへの配置を監視の段階で扱う。 |
| NFR-28 | 段階 9（計装でログの内容を定める） | ログに ToDo の本文を含めない計装を監視の段階で扱う。 |
| NFR-29 | 段階 9（New Relic の認証を監視の段階で定める） | New Relic の User キーを SSM Parameter Store から OIDC のロールで読む構成を監視の段階で扱う。 |
| NFR-30 | 段階 9（運用の対応時間を監視の段階で定める） | 通知への初動の対応時間を運用設計で扱う。 |
| NFR-31 | 段階 9（運用の対応時間を監視の段階で定める） | 対応時間外の通知の扱いを運用設計で扱う。 |
