# 脅威一覧: 個人用 ToDo アプリ

## 参照元

- `gates/gate-10.md`
- `docs/08-infra/architecture.md`
- `docs/08-infra/environments.md`
- `docs/07-nfr/requirements.md`
- `docs/09-observability/alerts.md`
- （入力）5-1 シーケンス図・データフロー
- （入力）4-5 openapi.yaml
- 脆弱性スキャンの結果（https://github.com/k3-ccsdd-ecosystem/todo2-infra/actions/runs/50224928592）

## データフロー図

```mermaid
flowchart LR
    subgraph INET[インターネット]
        USER[利用者のブラウザ]
    end
    subgraph CICD[CI/CD GitHub Actions]
        DEPLOY[GitHub Actions のデプロイ]
    end
    subgraph NR[監視の SaaS New Relic]
        NEWRELIC[New Relic]
    end
    subgraph CLOUD[AWS 東京リージョン]
        FECF[FE の HTTPS 配信]
        BECF[BE の HTTPS 配信]
        BEHOST[BE の実行ホスト]
        FES3[(FE の配信元ストレージ)]
        BEEBS[(BE のデータディスク)]
        BEART[(BE の配布物ストレージ)]
    end
    USER -->|静的配信の取得| FECF
    FECF -->|配信元の読み取り（OAC）| FES3
    USER -->|タスクの操作の要求| BECF
    BECF -->|origin への転送| BEHOST
    BEHOST -->|タスクの永続化| BEEBS
    DEPLOY -->|FE の配信物の同期| FES3
    DEPLOY -->|配布物の配置| BEART
    DEPLOY -->|SSM での展開| BEHOST
    BEHOST -. 監視データ .-> NEWRELIC
```

## 要素

| 要素 | 種類 | 構成要素 | 信頼境界 |
|---|---|---|---|
| 利用者のブラウザ | 外部実体 | （外部）利用者のブラウザ | インターネット |
| GitHub Actions のデプロイ | 外部実体 | （外部）GitHub Actions、（外部）AWS の OIDC デプロイロール | CI/CD（GitHub Actions） |
| New Relic | 外部実体 | （外部）New Relic | 監視の SaaS（New Relic） |
| FE の HTTPS 配信 | プロセス | RES-2 | AWS（東京リージョン） |
| BE の HTTPS 配信 | プロセス | RES-7 | AWS（東京リージョン） |
| BE の実行ホスト | プロセス | RES-3、RES-5、RES-6 | AWS（東京リージョン） |
| FE の配信元ストレージ | データストア | RES-1 | AWS（東京リージョン） |
| BE のデータディスク | データストア | RES-4 | AWS（東京リージョン） |
| BE の配布物ストレージ | データストア | RES-8 | AWS（東京リージョン） |

## データフロー

| データフロー | 送り手 | 受け手 | データ | 参照 | 境界を越える |
|---|---|---|---|---|---|
| 静的配信の取得 | 利用者のブラウザ | FE の HTTPS 配信 | FE の HTML・JS・CSS | （入力）8-2 環境とデプロイ方式 | はい |
| 配信元の読み取り（OAC） | FE の HTTPS 配信 | FE の配信元ストレージ | FE の静的ファイル | （入力）8-2 環境とデプロイ方式 | いいえ |
| タスクの操作の要求 | 利用者のブラウザ | BE の HTTPS 配信 | タスクの操作の要求 | API-1, API-2, API-3, API-4 | はい |
| origin への転送 | BE の HTTPS 配信 | BE の実行ホスト | タスクの操作の要求と応答 | API-1, API-2, API-3, API-4 | はい |
| タスクの永続化 | BE の実行ホスト | BE のデータディスク | タスクのデータ（ENT-1） | SEQ-1, SEQ-2, SEQ-3, SEQ-4 | いいえ |
| FE の配信物の同期 | GitHub Actions のデプロイ | FE の配信元ストレージ | FE のビルド成果物 | （入力）8-2 環境とデプロイ方式 | はい |
| 配布物の配置 | GitHub Actions のデプロイ | BE の配布物ストレージ | BE の配布物 | （入力）8-2 環境とデプロイ方式 | はい |
| SSM での展開 | GitHub Actions のデプロイ | BE の実行ホスト | デプロイのコマンドと配布物 | （入力）8-2 環境とデプロイ方式 | はい |

## 検討

| 対象 | 種類 | 結果 |
|---|---|---|
| 利用者のブラウザ | S | 該当なし（認証を設けない単一利用者で、なりすます資格情報が無い。NFR-14） |
| 利用者のブラウザ | R | 該当なし（単一利用者で操作の否認を問題にしない。NFR-14、NFR-21） |
| GitHub Actions のデプロイ | S | THR-6 |
| GitHub Actions のデプロイ | R | 該当なし（実行の記録が残る単一所有者の運用。NFR-21） |
| New Relic | S | 該当なし（監視データに ToDo の本文を含めず、認証は SSM の SecureString から読む。NFR-28、NFR-29） |
| New Relic | R | 該当なし（監視は単一所有者の運用で否認を問題にしない。NFR-21、NFR-22） |
| FE の HTTPS 配信 | S | 該当なし（HTTPS で配信元を保証する。NFR-12） |
| FE の HTTPS 配信 | T | 該当なし（配信元を非公開にし OAC からのみ読む。NFR-16、NFR-12） |
| FE の HTTPS 配信 | R | 該当なし（静的配信で利用者の操作を伴わない） |
| FE の HTTPS 配信 | I | 該当なし（公開の静的配信で機密データを持たない） |
| FE の HTTPS 配信 | D | THR-1 |
| FE の HTTPS 配信 | E | 該当なし（managed の CloudFront で利用者が実行環境を持たない） |
| BE の HTTPS 配信 | S | 該当なし（HTTPS で終端し配信元を保証する。NFR-12） |
| BE の HTTPS 配信 | T | 該当なし（viewer との通信を HTTPS で保護する。NFR-12） |
| BE の HTTPS 配信 | R | 該当なし（認証を設けない単一利用者で否認を問題にしない。NFR-14） |
| BE の HTTPS 配信 | I | 該当なし（viewer との通信を HTTPS で保護する。NFR-12） |
| BE の HTTPS 配信 | D | THR-2 |
| BE の HTTPS 配信 | E | 該当なし（managed の CloudFront で利用者が実行環境を持たない） |
| BE の実行ホスト | S | 該当なし（ingress を CloudFront の prefix list に限定し SSH を開けない。NFR-15、RES-6） |
| BE の実行ホスト | T | 該当なし（配布物の書き込みは承認した CI/CD のみ。NFR-17、NFR-20） |
| BE の実行ホスト | R | 該当なし（認証を設けない単一利用者・単一所有者の運用。NFR-14、NFR-21） |
| BE の実行ホスト | I | THR-3 |
| BE の実行ホスト | D | 該当なし（単一インスタンスの停止を許容する。過負荷は BE の HTTPS 配信の D で扱う。NFR-6） |
| BE の実行ホスト | E | 該当なし（インスタンスのロールを最小権限にする。RES-5、NFR-15） |
| FE の配信元ストレージ | T | 該当なし（非公開にし書き込みは承認した CI/CD のみ。NFR-16、NFR-20） |
| FE の配信元ストレージ | I | THR-4 |
| FE の配信元ストレージ | D | 該当なし（非公開で書き込みは承認した CI/CD のみ。NFR-16、NFR-20） |
| BE のデータディスク | T | 該当なし（ホストにのみアタッチし SSH を開けない。NFR-15、NFR-8） |
| BE のデータディスク | I | 該当なし（保存を暗号化し個人情報を含まない。NFR-13、NFR-10） |
| BE のデータディスク | D | 該当なし（復旧目標を定めず EBS で再起動・入れ替えでも保持する。NFR-8、NFR-9） |
| BE の配布物ストレージ | T | 該当なし（書き込みは承認した CI/CD のみ。NFR-17、NFR-20） |
| BE の配布物ストレージ | I | THR-5 |
| BE の配布物ストレージ | D | 該当なし（非公開で書き込みは承認した CI/CD のみ。再デプロイで復旧する） |
| 静的配信の取得 | T | 該当なし（HTTPS で保護する。NFR-12） |
| 静的配信の取得 | I | 該当なし（公開の静的配信で機密データを含まない） |
| 静的配信の取得 | D | 該当なし（配信の妨害は FE の HTTPS 配信の D で扱う） |
| 配信元の読み取り（OAC） | T | 該当なし（OAC で署名し AWS 内の読み取り。NFR-16） |
| 配信元の読み取り（OAC） | I | 該当なし（AWS 内の読み取りで機密データを含まない。NFR-16） |
| 配信元の読み取り（OAC） | D | 該当なし（AWS が管理する経路） |
| タスクの操作の要求 | T | 該当なし（HTTPS で保護する。NFR-12） |
| タスクの操作の要求 | I | 該当なし（HTTPS で保護し個人情報を含まない。NFR-12、NFR-10） |
| タスクの操作の要求 | D | 該当なし（過負荷は BE の HTTPS 配信の D で扱う） |
| origin への転送 | T | THR-8 |
| origin への転送 | I | THR-7 |
| origin への転送 | D | 該当なし（過負荷は BE の HTTPS 配信の D で扱う） |
| タスクの永続化 | T | 該当なし（ホスト内のアタッチされた EBS への書き込み。NFR-15） |
| タスクの永続化 | I | 該当なし（AWS 内の書き込みで保存を暗号化する。NFR-13） |
| タスクの永続化 | D | 該当なし（復旧目標を定めず EBS で保持する。NFR-8、NFR-9） |
| FE の配信物の同期 | T | 該当なし（承認した CI/CD が OIDC で書き込む。NFR-17、NFR-20） |
| FE の配信物の同期 | I | 該当なし（公開の静的配信で機密データを含まない） |
| FE の配信物の同期 | D | 該当なし（承認した CI/CD のみが同期する。NFR-20） |
| 配布物の配置 | T | 該当なし（承認した CI/CD が OIDC で書き込む。NFR-17、NFR-20） |
| 配布物の配置 | I | 該当なし（配布物に機密データを含まない） |
| 配布物の配置 | D | 該当なし（承認した CI/CD のみが配置する。NFR-20） |
| SSM での展開 | T | 該当なし（SSM 経由で承認した CI/CD のみが実行する。NFR-17、NFR-20） |
| SSM での展開 | I | 該当なし（SSM の経路を AWS が暗号化し配布物に機密データを含まない） |
| SSM での展開 | D | 該当なし（承認した CI/CD のみが展開する。NFR-20） |

## 脅威

| ID | 対象 | 種類 | 脅威 | 構成要素 | 既存の対策 | 検知 |
|---|---|---|---|---|---|---|
| THR-1 | FE の HTTPS 配信 | D | 攻撃者が FE の配信に大量の要求を送り、WAF が無いため絞り込めず、配信とコストに影響する | RES-2 | なし | なし |
| THR-2 | BE の HTTPS 配信 | D | 攻撃者が BE の配信に大量・不正な要求を送り、WAF が無いため origin の EC2 に届き、単一インスタンスの BE を過負荷にする | RES-7 | RES-6、NFR-32 | ALT-1、ALT-2 |
| THR-3 | BE の実行ホスト | I | ホストを侵害した攻撃者が、送信が 0.0.0.0/0 で全開のため、任意の宛先へデータを持ち出す | RES-6 | NFR-15、RES-5 | なし |
| THR-4 | FE の配信元ストレージ | I | 保存の暗号化が顧客管理鍵でないため、鍵の管理・失効を所有者が制御できず、保存データの機密性の管理が弱い | RES-1 | NFR-13、NFR-16 | なし |
| THR-5 | BE の配布物ストレージ | I | 保存の暗号化が顧客管理鍵でないため、鍵の管理・失効を所有者が制御できず、配布物の機密性の管理が弱い | RES-8 | NFR-13 | なし |
| THR-6 | GitHub Actions のデプロイ | S | 攻撃者が正規のデプロイ元になりすまし、不正な配布物を稼働環境に展開する | （外部）GitHub Actions、（外部）AWS の OIDC デプロイロール | NFR-17、NFR-20、NFR-21 | なし |
| THR-7 | origin への転送 | I | CloudFront から EC2 への転送が HTTP のため、攻撃者が公開経路でタスクの操作の要求と応答を傍受する | RES-7、RES-3 | RES-6 | なし |
| THR-8 | origin への転送 | T | CloudFront から EC2 への転送が HTTP のため、攻撃者が公開経路でタスクの操作の要求を改ざんする | RES-7、RES-3 | RES-6 | なし |

## スキャンの指摘

| 指摘 | 対象 | 重大度 | 脅威 |
|---|---|---|---|
| AWS-0011 | modules/frontend/main.tf:53 | HIGH | THR-1 |
| AWS-0011 | modules/backend/main.tf:255 | HIGH | THR-2 |
| AWS-0104 | modules/backend/main.tf:164 | CRITICAL | THR-3 |
| AWS-0132 | modules/frontend/main.tf:27 | HIGH | THR-4 |
| AWS-0132 | modules/backend/main.tf:58 | HIGH | THR-5 |
