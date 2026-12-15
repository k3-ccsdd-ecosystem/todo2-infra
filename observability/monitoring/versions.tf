terraform {
  required_version = ">= 1.14, < 2.0"

  required_providers {
    # 監視のモジュールは provider のブロックを持たない（認証は root の envs/<環境>/ が
    # 環境変数で渡す。構成規約「監視（段階 9）」）
    newrelic = {
      source  = "newrelic/newrelic"
      version = ">= 3.102, < 4.0"
    }
  }
}
