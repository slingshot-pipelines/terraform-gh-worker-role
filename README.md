# terraform-gh-worker-role

Terraform module that creates the IAM role GitHub Actions workflows assume through GitHub OIDC. Its assume-role policy is built by [terraform-gh-oidc-trust-policy](https://github.com/slingshot-pipelines/terraform-gh-oidc-trust-policy), which trusts only GitHub's immutable `sub` claims (`repo:<owner>@<owner_id>/<repo>@<repo_id>:*`). Owner and repository IDs are looked up with the GitHub provider.

Used by [slingshot-pipelines](https://slingshot-pipelines.github.io/docs/) components.

## What it creates

- An `aws_iam_role` trusted by the listed GitHub repositories
- Optionally, an inline policy (`inline_policy_json`) and a permissions boundary (`permissions_boundary_arn`)

With no inline policy the role has no permissions of its own; attach them outside the module using the `role_name` output.

## Usage

```hcl
provider "github" {
  # token with read access to the organization and repositories (GITHUB_TOKEN)
}

module "worker_role" {
  source = "git::https://github.com/slingshot-pipelines/terraform-gh-worker-role.git?ref=<tag>"

  name = "github-actions-worker"

  github_repositories = [
    {
      owner            = { type = "organization", name = "octo-org" }
      repository_names = ["octo-repo", "another-repo"]
    },
  ]

  inline_policy_json = data.aws_iam_policy_document.permissions.json
}
```

Use `repository_names = ["*"]` to trust every repository of an owner.

## Requirements

- Terraform >= 1.9, AWS provider >= 5.0, GitHub provider (`integrations/github`) >= 6.0 configured by the caller
- The IAM OIDC identity provider for `token.actions.githubusercontent.com` in the target account (its ARN is looked up unless `oidc_provider_arn` is set)
- Repositories created before 2026-07-15 must opt in to [immutable subject claims](https://github.blog/changelog/2026-04-23-immutable-subject-claims-for-github-actions-oidc-tokens/) before they can assume the role
- The role is trusted for every ref and environment of the listed repositories

> **Note:** the trust policy module is currently referenced by branch (`main.tf`). Pin it to a release tag once it is merged and released.

<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
