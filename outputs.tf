output "role_arn" {
  description = "ARN of the IAM role"
  value       = aws_iam_role.this.arn
}

output "role_name" {
  description = "Name of the IAM role"
  value       = aws_iam_role.this.name
}

output "subjects" {
  description = "The immutable OIDC `sub` patterns the role trusts"
  value       = module.trust_policy.subjects
}
