# Uses the GitHub connection that already exists in this account.
data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

locals {
  github_provider_arn = data.aws_iam_openid_connect_provider.github.arn
}
