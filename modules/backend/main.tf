data "aws_caller_identity" "current" {}

# 既定の VPC とサブネットに置く（構成図に VPC・サブネットのリソースを持たないため、既定のものを使う）
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

data "aws_subnet" "selected" {
  id = local.subnet_id
}

# BE の実行ホストの AMI（Amazon Linux 2023 の x86_64。SSM Agent を含む）。
# 配布物は x86_64 の runner で作るため、インスタンスの CPU も x86_64 にする（構成規約）
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# CloudFront の origin 向けの IP の範囲（この範囲からだけ BE の受け口を開ける。NFR-15）
data "aws_ec2_managed_prefix_list" "cloudfront_origin" {
  name = "com.amazonaws.global.cloudfront.origin-facing"
}

locals {
  # バケット名を全体で一意にするため、接頭辞にアカウント ID とリージョンを付ける（frontend と同じ付け方）
  artifact_bucket_name = "${var.name_prefix}-be-artifacts-${data.aws_caller_identity.current.account_id}-${var.region}"
  subnet_id            = data.aws_subnets.default.ids[0]

  # APM エージェントのライセンスキーを置く SSM Parameter Store の SecureString のパラメータ名。
  # 所有者が値を置き、Terraform はパラメータを作らず値を読むデータソースも使わない（state に値を入れない）。
  # BE のホストが起動の前にインスタンスのロールで読む（構成規約「BE のホストのライセンスキー（段階 9）」）
  newrelic_license_parameter_name = "/newrelic/license-key"
}

# ---------------------------------------------------------------------------
# RES-8 BE の配布物の置き場（非公開・暗号化の S3 バケット。NFR-13）
# ---------------------------------------------------------------------------

resource "aws_s3_bucket" "artifacts" {
  bucket = local.artifact_bucket_name
}

resource "aws_s3_bucket_public_access_block" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# ---------------------------------------------------------------------------
# RES-5 BE のインスタンスの権限（IAM ロール / インスタンスプロファイル。SSM と配布物の読み取り。NFR-15）
# ---------------------------------------------------------------------------

data "aws_iam_policy_document" "assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "be" {
  name               = "${var.name_prefix}-be"
  assume_role_policy = data.aws_iam_policy_document.assume.json
}

# Systems Manager の管理対象にする（SSH の口を開けずに操作・デプロイを行う。NFR-15）
resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.be.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# 配布物の S3 バケット（RES-8）の読み取りだけを許す
data "aws_iam_policy_document" "artifact_read" {
  statement {
    sid       = "ReadArtifacts"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.artifacts.arn}/*"]
  }

  statement {
    sid       = "ListArtifacts"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.artifacts.arn]
  }
}

resource "aws_iam_role_policy" "artifact_read" {
  name   = "${var.name_prefix}-be-artifact-read"
  role   = aws_iam_role.be.id
  policy = data.aws_iam_policy_document.artifact_read.json
}

# APM エージェントのライセンスキーの SSM パラメータだけを読む権限（SLI-1 の計装。段階 9）。
# ARN をそのパラメータ 1 つに絞る（構成規約「そのパラメータの ARN だけに絞った ssm:GetParameter」）
data "aws_iam_policy_document" "newrelic_license_read" {
  statement {
    sid       = "ReadNewRelicLicense"
    effect    = "Allow"
    actions   = ["ssm:GetParameter"]
    resources = ["arn:aws:ssm:${var.region}:${data.aws_caller_identity.current.account_id}:parameter${local.newrelic_license_parameter_name}"]
  }
}

resource "aws_iam_role_policy" "newrelic_license_read" {
  name   = "${var.name_prefix}-be-newrelic-license-read"
  role   = aws_iam_role.be.id
  policy = data.aws_iam_policy_document.newrelic_license_read.json
}

resource "aws_iam_instance_profile" "be" {
  name = "${var.name_prefix}-be"
  role = aws_iam_role.be.name
}

# ---------------------------------------------------------------------------
# RES-6 BE のネットワークの入出力の制御（セキュリティグループ。SSH の口を開けない。NFR-15、NFR-12）
# ---------------------------------------------------------------------------

resource "aws_security_group" "be" {
  name        = "${var.name_prefix}-be"
  description = "todo2 BE ingress. Accept only from CloudFront origin"
  vpc_id      = data.aws_vpc.default.id
}

# CloudFront の origin の IP の範囲からだけ、BE のポートを受ける（SSH は開けない。NFR-15）
resource "aws_vpc_security_group_ingress_rule" "from_cloudfront" {
  security_group_id = aws_security_group.be.id
  description       = "From CloudFront origin to BE port"
  from_port         = var.port
  to_port           = var.port
  ip_protocol       = "tcp"
  prefix_list_id    = data.aws_ec2_managed_prefix_list.cloudfront_origin.id
}

# 送信は HTTPS（TCP 443）だけに絞る（SSM・配布物の取得・Node.js の導入に必要な HTTPS のみを許可。
# 侵害時に任意の宛先・ポートへデータを持ち出せる経路を減らす。THR-3 の対策）
resource "aws_vpc_security_group_egress_rule" "https" {
  security_group_id = aws_security_group.be.id
  description       = "Allow HTTPS egress only"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

# ---------------------------------------------------------------------------
# RES-3 BE の実行ホスト（EC2 のインスタンス。Node.js 24 で BE を動かす。NFR-1、NFR-2、NFR-5）
# ---------------------------------------------------------------------------

resource "aws_instance" "be" {
  ami                         = data.aws_ssm_parameter.al2023.value
  instance_type               = var.instance_type
  subnet_id                   = local.subnet_id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.be.id]
  iam_instance_profile        = aws_iam_instance_profile.be.name

  user_data = templatefile("${path.module}/user_data.sh.tftpl", {
    port                            = var.port
    cors_origin                     = var.cors_origin
    database_path                   = var.database_path
    apm_app_name                    = var.apm_app_name
    region                          = var.region
    newrelic_license_parameter_name = local.newrelic_license_parameter_name
  })

  # ユーザーデータ（systemd のユニットを作る）が変わったらホストを入れ替える。
  # 既定では user_data の変更は初回の起動でだけ実行され、計装のユニットの変更が届かないため（構成規約）
  user_data_replace_on_change = true

  # 保存の暗号化（NFR-13）
  root_block_device {
    encrypted   = true
    volume_type = "gp3"
  }

  # IMDSv2 を必須にする
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  # 作った後の AMI の変化ではホストを入れ替えない（構成規約。core の L392）。
  # ami を最新の AMI を指す公開のパラメータから取るため、AWS が新しい AMI を公開すると、
  # 関係の無い apply で変えていないホストが入れ替わり、デプロイの実行の再実行まで BE が止まる。
  # ホストを作るとき（user_data の変更で入れ替えるときを含む）は、その時点の設定の AMI で作られる
  lifecycle {
    ignore_changes = [ami]
  }

  tags = {
    Name = "${var.name_prefix}-be"
  }
}

# ---------------------------------------------------------------------------
# RES-4 BE のデータの永続ディスク（暗号化の EBS ボリューム。SQLite のファイルを置く。NFR-8、NFR-13）
# ---------------------------------------------------------------------------

resource "aws_ebs_volume" "data" {
  availability_zone = data.aws_subnet.selected.availability_zone
  size              = var.data_volume_size
  type              = "gp3"
  encrypted         = true

  tags = {
    Name = "${var.name_prefix}-be-data"
  }
}

resource "aws_volume_attachment" "data" {
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.data.id
  instance_id = aws_instance.be.id

  # ホストの入れ替えでボリュームを古いホストから切り離すとき、先にインスタンスを停止する。
  # マウントしたままの切り離しは止まることがあるため（構成規約）
  stop_instance_before_detaching = true
}

# ---------------------------------------------------------------------------
# RES-7 BE の HTTPS 配信（CloudFront の配信。HTTPS を終端する。NFR-12）
# ---------------------------------------------------------------------------

# API のため、キャッシュせずに要求をそのまま origin へ渡す
data "aws_cloudfront_cache_policy" "disabled" {
  name = "Managed-CachingDisabled"
}

data "aws_cloudfront_origin_request_policy" "all_viewer_except_host" {
  name = "Managed-AllViewerExceptHostHeader"
}

resource "aws_cloudfront_distribution" "be" {
  enabled     = true
  comment     = "${var.name_prefix} BE"
  price_class = "PriceClass_200"

  origin {
    domain_name = aws_instance.be.public_dns
    origin_id   = "be-ec2"

    custom_origin_config {
      http_port              = var.port
      https_port             = 443
      origin_protocol_policy = "http-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  default_cache_behavior {
    target_origin_id         = "be-ec2"
    viewer_protocol_policy   = "redirect-to-https"
    allowed_methods          = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods           = ["GET", "HEAD"]
    cache_policy_id          = data.aws_cloudfront_cache_policy.disabled.id
    origin_request_policy_id = data.aws_cloudfront_origin_request_policy.all_viewer_except_host.id
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }
}
