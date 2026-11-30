module "trust_policy" {
  # TODO: pin to a release tag once the trust policy module is merged and released
  source = "git::https://github.com/slingshot-pipelines/terraform-gh-oidc-trust-policy.git?ref=claude/magical-lamport-nxamw9"

  github_repositories = var.github_repositories
  oidc_provider_arn   = var.oidc_provider_arn
  audience            = var.audience
}

resource "aws_iam_role" "this" {
  name                 = var.name
  path                 = var.path
  description          = var.description
  assume_role_policy   = module.trust_policy.json
  permissions_boundary = var.permissions_boundary_arn
  max_session_duration = var.max_session_duration
  tags                 = var.tags
}

resource "aws_iam_role_policy" "inline" {
  count = var.inline_policy_json == null ? 0 : 1

  name   = var.name
  role   = aws_iam_role.this.id
  policy = var.inline_policy_json
}
