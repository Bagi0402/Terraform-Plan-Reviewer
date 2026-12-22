# WHO can use the role: only pull request runs from this exact repo.
data "aws_iam_policy_document" "trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.github_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:Bagi0402@80113786/Terraform-Plan-Reviewer@1506587870:pull_request"]
    }
  }
}

resource "aws_iam_role" "plan" {
  name               = "terraform-plan-reviewer"
  description        = "Read-only role for terraform plan and Bedrock reviews"
  assume_role_policy = data.aws_iam_policy_document.trust.json
}

# WHAT the role can do: look, but not change anything.
data "aws_iam_policy_document" "permissions" {
  # Find the state file
  statement {
    sid       = "ListStateBucket"
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::tf-plan-reviewer-state-df62d49e"]
  }

  # Read the sample's state file only
  statement {
    sid       = "ReadSampleState"
    actions   = ["s3:GetObject"]
    resources = ["arn:aws:s3:::tf-plan-reviewer-state-df62d49e/sample/terraform.tfstate"]
  }

  # Read the demo bucket's settings, not its files
  statement {
    sid = "ReadDemoBucketSettings"
    actions = [
      "s3:ListBucket",
      "s3:ListTagsForResource",
      "s3:GetBucket*",
      "s3:GetAccelerateConfiguration",
      "s3:GetEncryptionConfiguration",
      "s3:GetLifecycleConfiguration",
      "s3:GetReplicationConfiguration",
    ]
    resources = ["arn:aws:s3:::plan-reviewer-demo-*"]
  }

  # Read network details. AWS needs "*" for these Describe actions.
  statement {
    sid = "ReadNetwork"
    actions = [
      "ec2:DescribeVpcs",
      "ec2:DescribeVpcAttribute",
      "ec2:DescribeNetworkAcls",
      "ec2:DescribeRouteTables",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeSecurityGroupRules",
    ]
    resources = ["*"]
  }

  # Call one AI model, in Sydney only
  statement {
    sid       = "CallNovaLite"
    actions   = ["bedrock:InvokeModel"]
    resources = ["arn:aws:bedrock:ap-southeast-2::foundation-model/amazon.nova-lite-v1:0"]
  }
}

resource "aws_iam_role_policy" "plan" {
  name   = "plan-and-review"
  role   = aws_iam_role.plan.id
  policy = data.aws_iam_policy_document.permissions.json
}

output "role_arn" {
  value = aws_iam_role.plan.arn
}
