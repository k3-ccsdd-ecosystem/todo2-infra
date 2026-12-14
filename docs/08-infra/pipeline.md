# 連携の確認記録: 個人用 ToDo アプリ

## 参照元

- `docs/08-infra/environments.md`

## 確認

| 確認 | 対象 | 結果 | 確かめたコマンド |
|---|---|---|---|
| state のバケットの値が GitHub の secret にある | TF_STATE_BUCKET | 合格 | `gh secret list` |
| plan 用のロールの値が GitHub の secret にある | AWS_PLAN_ROLE_ARN | 合格 | `gh secret list` |
| apply 用のロールの値が environment poc の secret にある | AWS_APPLY_ROLE_ARN（environment poc） | 合格 | `gh secret list --env poc` |
| リージョンの値が GitHub の変数にある | AWS_REGION | 合格 | `gh variable list` |
| environment の承認者が 8-2 と同じ | poc（承認者 kokko333） | 合格 | `gh api repos/k3-ccsdd-ecosystem/todo2-infra/environments/poc` |
| デプロイできるブランチが main だけ | poc（main のみ） | 合格 | `gh api repos/k3-ccsdd-ecosystem/todo2-infra/environments/poc/deployment-branch-policies` |
| 外部の貢献者の workflow の承認の設定 | all_external_contributors | 合格 | `gh api repos/k3-ccsdd-ecosystem/todo2-infra/actions/permissions/fork-pr-contributor-approval` |
