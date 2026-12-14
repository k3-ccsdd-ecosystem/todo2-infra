variable "name_prefix" {
  description = "リソース名の接頭辞（製品名）。FE の配信元の S3 バケット名と OAC の名前に使う"
  type        = string
}

variable "region" {
  description = "リソースを作るリージョン。FE の配信元の S3 バケット名を全体で一意にするために使う"
  type        = string
}
