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
    "octo-org/octo-repo",
    "octo-org/another-repo",
  ]

  inline_policy_json = data.aws_iam_policy_document.permissions.json
}
```

`github_repositories` is a list of `<owner>/<repo>` slugs; the owner may be an organization or a user. Use `octo-org/*` to trust every repository of an owner.

## Requirements

- Terraform >= 1.9, AWS provider >= 5.0, GitHub provider (`integrations/github`) >= 6.0 configured by the caller
- The IAM OIDC identity provider for `token.actions.githubusercontent.com` in the target account (its ARN is looked up unless `oidc_provider_arn` is set)
- Repositories created before 2026-07-15 must opt in to [immutable subject claims](https://github.blog/changelog/2026-04-23-immutable-subject-claims-for-github-actions-oidc-tokens/) before they can assume the role
- The role is trusted for every ref and environment of the listed repositories

> **Note:** the trust policy module is currently referenced by branch (`main.tf`). Pin it to a release tag once it is merged and released.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.0 |
| <a name="requirement_github"></a> [github](#requirement\_github) | >= 6.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_trust_policy"></a> [trust\_policy](#module\_trust\_policy) | git::https://github.com/slingshot-pipelines/terraform-gh-oidc-trust-policy.git | claude/magical-lamport-nxamw9 |

## Resources

| Name | Type |
|------|------|
| [aws_iam_role.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.inline](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_audience"></a> [audience](#input\_audience) | Expected `aud` claim of the OIDC token | `string` | `"sts.amazonaws.com"` | no |
| <a name="input_description"></a> [description](#input\_description) | Description of the IAM role | `string` | `null` | no |
| <a name="input_github_repositories"></a> [github\_repositories](#input\_github\_repositories) | GitHub repositories whose workflows may assume the role, grouped by owner. Each entry has an `owner` (`type` is `organization` or `user`, `name` is its login) and a list of `repository_names`, each of which may be `*` to trust every repository of that owner. Passed to the terraform-gh-oidc-trust-policy module, which matches GitHub's immutable `sub` claim. | <pre>list(object({<br/>    owner = object({<br/>      type = string<br/>      name = string<br/>    })<br/>    repository_names = list(string)<br/>  }))</pre> | n/a | yes |
| <a name="input_inline_policy_json"></a> [inline\_policy\_json](#input\_inline\_policy\_json) | JSON of an inline policy to attach to the role. When null, the role has no permissions of its own | `string` | `null` | no |
| <a name="input_max_session_duration"></a> [max\_session\_duration](#input\_max\_session\_duration) | Maximum session duration of the role, in seconds | `number` | `3600` | no |
| <a name="input_name"></a> [name](#input\_name) | Name of the IAM role | `string` | n/a | yes |
| <a name="input_oidc_provider_arn"></a> [oidc\_provider\_arn](#input\_oidc\_provider\_arn) | ARN of the IAM OIDC identity provider for GitHub Actions. When null, it is looked up in the current AWS account | `string` | `null` | no |
| <a name="input_path"></a> [path](#input\_path) | Path of the IAM role | `string` | `"/"` | no |
| <a name="input_permissions_boundary_arn"></a> [permissions\_boundary\_arn](#input\_permissions\_boundary\_arn) | ARN of a permissions boundary policy for the role | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to the role | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_role_arn"></a> [role\_arn](#output\_role\_arn) | ARN of the IAM role |
| <a name="output_role_name"></a> [role\_name](#output\_role\_name) | Name of the IAM role |
| <a name="output_subjects"></a> [subjects](#output\_subjects) | The immutable OIDC `sub` patterns the role trusts |
<!-- END_TF_DOCS -->
