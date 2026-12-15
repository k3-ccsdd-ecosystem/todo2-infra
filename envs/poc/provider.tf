provider "aws" {
  region = local.region

  default_tags {
    tags = {
      Project     = local.name_prefix
      Environment = "poc"
      ManagedBy   = "terraform"
      Stack       = "envs/poc"
    }
  }
}

# New Relic の provider の認証（アカウント ID、キー、リージョン）はコードに書かない。
# plan と apply の job が環境変数 NEW_RELIC_ACCOUNT_ID・NEW_RELIC_API_KEY・NEW_RELIC_REGION
# で渡す（構成規約「監視（段階 9）」）
provider "newrelic" {}
