# ---------------------------------------------------------------------------
# aws-news-notifier（homehub で動く AWS 新機能の Discord 通知）の日本語要約用ユーザー
#   Bedrock の Claude Haiku 4.5 を呼び出すことだけ許可する。
#   アクセスキーは state に秘密を残さないよう Terraform では作らず CLI で発行する。
# ---------------------------------------------------------------------------
data "aws_caller_identity" "aws_news_notifier" {}

locals {
  aws_news_notifier_model = "anthropic.claude-haiku-4-5-20251001-v1:0"
}

resource "aws_iam_user" "aws_news_notifier" {
  name = "aws-news-notifier"
}

resource "aws_iam_user_policy" "aws_news_notifier" {
  name = "aws-news-notifier-bedrock-invoke"
  user = aws_iam_user.aws_news_notifier.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "InvokeHaiku"
      Effect = "Allow"
      Action = "bedrock:InvokeModel"
      # jp. の推論プロファイルは東京と大阪のどちらかで処理される
      Resource = [
        "arn:aws:bedrock:ap-northeast-1:${data.aws_caller_identity.aws_news_notifier.account_id}:inference-profile/jp.${local.aws_news_notifier_model}",
        "arn:aws:bedrock:ap-northeast-1::foundation-model/${local.aws_news_notifier_model}",
        "arn:aws:bedrock:ap-northeast-3::foundation-model/${local.aws_news_notifier_model}",
      ]
    }]
  })
}
