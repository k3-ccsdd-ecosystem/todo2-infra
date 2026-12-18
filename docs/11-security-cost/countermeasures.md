# 対策一覧: 個人用 ToDo アプリ

## 参照元

- `docs/11-security-cost/threats.md`
- `docs/11-security-cost/cost.md`

## 単価

| サービス | 項目 | 単位 | 単価（USD） | 出所 | 取得日 |
|---|---|---|---|---|---|
| awswaf | USE1-WebACLV2（$5.00 per web ACL created (prorated hourly)） | Month | 5.0000000000 | https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/awswaf/current/us-east-1/index.csv（版 20261203020826） | 2026-12-18 |
| awswaf | USE1-RuleV2（$1.00 per rule created (prorated hourly)） | Month | 1.0000000000 | https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/awswaf/current/us-east-1/index.csv（版 20261203020826） | 2026-12-18 |
| awswaf | USE1-RequestV2-Tier1（$0.60 per million requests processed） | Request | 0.0000006000 | https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/awswaf/current/us-east-1/index.csv（版 20261203020826） | 2026-12-18 |
| awskms | ap-northeast-1-KMS-Keys（$1 per customer managed KMS key version in Asia Pacific (Tokyo)） | Keys | 1.0000000000 | https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/awskms/current/ap-northeast-1/index.csv（版 20261210175552） | 2026-12-18 |
| awskms | ap-northeast-1-KMS-Requests（$0.03 per 10000 KMS requests in Asia Pacific (Tokyo)） | Requests | 0.0000030000 | https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/awskms/current/ap-northeast-1/index.csv（版 20261210175552） | 2026-12-18 |

## 対策

| 脅威 | 案 | 対策 | 置き場 | 月額（USD） | 残存リスク |
|---|---|---|---|---|---|
| THR-1 | 案 1 | 追加しない | なし | 0.00 | 大量要求を絞り込めず、配信とコストの急増が残る（NFR-25 の予算の通知で気づく） |
| THR-1 | 案 2 | FE の CloudFront に AWS WAF の web ACL（レート制限ルール 1 つ）を付ける | controls/waf/ | 6.01 | レート制限内の過負荷と、ルールが拾わない要求が残る |
| THR-2 | 案 1 | 追加しない（既存の RES-6 の prefix list と ALT-1・ALT-2 の検知で対応） | なし | 0.00 | prefix list を通る大量要求が単一の EC2 に届く過負荷が残る（ALT-1・ALT-2 で検知） |
| THR-2 | 案 2 | BE の CloudFront に AWS WAF の web ACL（レート制限ルール 1 つ）を付ける | controls/waf/ | 6.04 | レート制限内の過負荷が残る |
| THR-3 | 案 1 | 追加しない | なし | 0.00 | 侵害時に任意の宛先へのデータ持ち出しが残る |
| THR-3 | 案 2 | RES-6 の送信（egress）を TCP 443 に絞る（SSM・配布物の取得・Node.js の導入に必要な HTTPS だけを許可） | modules/backend/ | 0.00 | 443 で許可する正規の経路を悪用する持ち出しが残る |
| THR-4 | 案 1 | 追加しない（SSE-S3（AES256）のまま） | なし | 0.00 | 鍵の管理・失効を所有者が制御できない点が残る |
| THR-4 | 案 2 | RES-1 を顧客管理の KMS 鍵（CMK）の SSE-KMS にする（鍵を controls に新設し、modules/frontend の暗号化設定を変える） | controls/kms/ | 1.00 | 鍵の運用（ローテーション・権限）の負担が残る |
| THR-5 | 案 1 | 追加しない（SSE-S3（AES256）のまま） | なし | 0.00 | 鍵の管理・失効を所有者が制御できない点が残る |
| THR-5 | 案 2 | RES-8 を顧客管理の KMS 鍵（CMK）の SSE-KMS にする（鍵を controls に新設し、modules/backend の暗号化設定を変える） | controls/kms/ | 1.00 | 鍵の運用（ローテーション・権限）の負担が残る |
| THR-6 | 案 1 | 追加しない（既存の OIDC・environment の承認・単一所有者で対応。NFR-17・NFR-20・NFR-21） | なし | 0.00 | 所有者の GitHub アカウントや OIDC の信頼設定が侵害された場合が残る（運用で管理） |
| THR-7 | 案 1 | 追加しない（RES-6 で接続元を CloudFront の prefix list に限定） | なし | 0.00 | AWS ネットワーク内の公開経路での傍受が残る |
| THR-7 | 案 2 | CloudFront から EC2 への転送を HTTPS 化する（RES-7 の origin_protocol_policy を https-only にし、RES-3 に証明書を置く） | modules/backend/ | 0.00 | EC2 の公開 DNS 名に一致する信頼された証明書の取得・運用が課題として残る |
| THR-8 | 案 1 | 追加しない（RES-6 で接続元を CloudFront の prefix list に限定） | なし | 0.00 | AWS ネットワーク内の公開経路での改ざんが残る |
| THR-8 | 案 2 | CloudFront から EC2 への転送を HTTPS 化する（THR-7 の案 2 と同じ変更） | modules/backend/ | 0.00 | THR-7 の案 2 と同じ課題が残る |
