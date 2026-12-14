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
