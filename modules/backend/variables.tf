variable "name_prefix" {
  description = "リソース名の接頭辞（製品名）。BE の配布物の S3 バケット名や IAM・セキュリティグループの名前に使う"
  type        = string
}

variable "region" {
  description = "リソースを作るリージョン。BE の配布物の S3 バケット名を全体で一意にするために使う"
  type        = string
}

variable "cors_origin" {
  description = "BE が許可する FE の配信元（環境変数 CORS_ORIGIN）。FE の CloudFront の URL を渡す"
  type        = string
}

variable "port" {
  description = "BE のプロセスが待ち受けるポート（環境変数 PORT）。CloudFront の origin と、セキュリティグループの受け口に使う"
  type        = number
  default     = 3000
}

variable "instance_type" {
  description = "BE の EC2 のインスタンスの種類。単一利用者向けの低コストの構成にする"
  type        = string
  default     = "t3a.micro"
}

variable "data_volume_size" {
  description = "BE のデータの永続ディスク（EBS）の容量（GiB）"
  type        = number
  default     = 8
}

variable "database_path" {
  description = "SQLite のファイルを置く永続ディスク上のパス（環境変数 DATABASE_PATH）。/opt/app/releases/ の外に置く"
  type        = string
  default     = "/mnt/data/todo.db"
}

variable "apm_app_name" {
  description = "BE の APM アプリ名（環境変数 NEW_RELIC_APP_NAME）。SLI-1 の計測元の APM エージェントが報告するアプリ名で、ALT-1 の NRQL の appName と同じ値にする"
  type        = string
}
