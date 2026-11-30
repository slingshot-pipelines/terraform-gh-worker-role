variable "name" {
  description = "Name of the IAM role"
  type        = string
}

variable "github_repositories" {
  description = <<-EOT
    GitHub repositories whose workflows may assume the role, grouped by owner. Each entry has an `owner` (`type` is `organization` or `user`, `name` is its login) and a list of `repository_names`, each of which may be `*` to trust every repository of that owner. Passed to the terraform-gh-oidc-trust-policy module, which matches GitHub's immutable `sub` claim.
  EOT
  type = list(object({
    owner = object({
      type = string
      name = string
    })
    repository_names = list(string)
  }))

  validation {
    condition     = length(var.github_repositories) > 0
    error_message = "github_repositories must contain at least one element."
  }

  validation {
    condition     = alltrue([for r in var.github_repositories : length(r.repository_names) > 0])
    error_message = "Every github_repositories entry must have at least one repository_names element (use \"*\" for all repositories of the owner)."
  }
}

variable "oidc_provider_arn" {
  description = "ARN of the IAM OIDC identity provider for GitHub Actions. When null, it is looked up in the current AWS account"
  type        = string
  default     = null
}

variable "audience" {
  description = "Expected `aud` claim of the OIDC token"
  type        = string
  default     = "sts.amazonaws.com"
}

variable "inline_policy_json" {
  description = "JSON of an inline policy to attach to the role. When null, the role has no permissions of its own"
  type        = string
  default     = null
}

variable "permissions_boundary_arn" {
  description = "ARN of a permissions boundary policy for the role"
  type        = string
  default     = null
}

variable "max_session_duration" {
  description = "Maximum session duration of the role, in seconds"
  type        = number
  default     = 3600

  validation {
    condition     = var.max_session_duration >= 3600 && var.max_session_duration <= 43200
    error_message = "max_session_duration must be between 3600 and 43200 seconds."
  }
}

variable "path" {
  description = "Path of the IAM role"
  type        = string
  default     = "/"
}

variable "description" {
  description = "Description of the IAM role"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to the role"
  type        = map(string)
  default     = {}
}
