mock_provider "aws" {
  mock_data "aws_iam_openid_connect_provider" {
    defaults = {
      arn = "arn:aws:iam::111122223333:oidc-provider/token.actions.githubusercontent.com"
    }
  }
}

mock_provider "github" {}

override_data {
  target = module.trust_policy.data.github_rest_api.owner["octo-org"]
  values = {
    body = "{\"login\":\"octo-org\",\"id\":123456,\"type\":\"Organization\"}"
  }
}

override_data {
  target = module.trust_policy.data.github_repository.this["octo-org/octo-repo"]
  values = {
    name    = "octo-repo"
    repo_id = 456789
  }
}

override_data {
  target = module.trust_policy.data.aws_iam_policy_document.trust
  values = {
    json = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"sts:AssumeRoleWithWebIdentity\",\"Principal\":{\"Federated\":\"arn:aws:iam::111122223333:oidc-provider/token.actions.githubusercontent.com\"}}]}"
  }
}

variables {
  name                = "gh-worker"
  github_repositories = ["octo-org/octo-repo"]
}

run "minimal_role" {
  command = plan

  assert {
    condition     = aws_iam_role.this.name == "gh-worker" && aws_iam_role.this.max_session_duration == 3600
    error_message = "Role name and default session duration"
  }

  assert {
    condition     = jsonencode(output.subjects) == jsonencode(["repo:octo-org@123456/octo-repo@456789:*"])
    error_message = "Subjects come from the trust policy module"
  }

  assert {
    condition     = strcontains(aws_iam_role.this.assume_role_policy, "sts:AssumeRoleWithWebIdentity")
    error_message = "Role should use the trust module's policy"
  }

  assert {
    condition     = length(aws_iam_role_policy.inline) == 0
    error_message = "No inline policy unless provided"
  }
}

run "inline_policy_boundary_and_session" {
  command = plan

  variables {
    inline_policy_json       = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    permissions_boundary_arn = "arn:aws:iam::111122223333:policy/boundary"
    max_session_duration     = 7200
    tags                     = { team = "platform" }
  }

  assert {
    condition     = length(aws_iam_role_policy.inline) == 1
    error_message = "Inline policy should be created"
  }

  assert {
    condition     = aws_iam_role.this.permissions_boundary == "arn:aws:iam::111122223333:policy/boundary" && aws_iam_role.this.max_session_duration == 7200 && aws_iam_role.this.tags.team == "platform"
    error_message = "Boundary, session duration and tags should be forwarded"
  }
}

run "rejects_short_session" {
  command = plan
  variables {
    max_session_duration = 900
  }
  expect_failures = [var.max_session_duration]
}

run "rejects_empty_repositories" {
  command = plan
  variables {
    github_repositories = []
  }
  expect_failures = [var.github_repositories]
}

run "rejects_bad_slug" {
  command = plan
  variables {
    github_repositories = ["octo-org"]
  }
  expect_failures = [var.github_repositories]
}
