output "stream_arn" {
  description = "ARN of the Kinesis Video Stream"
  value       = aws_kinesis_video_stream.stream.arn
}

output "stream_name" {
  description = "Name of the Kinesis Video Stream"
  value       = aws_kinesis_video_stream.stream.name
}

output "stream_creation_time" {
  description = "Creation time of the Kinesis Video Stream"
  value       = aws_kinesis_video_stream.stream.creation_time
}

output "iam_user_name" {
  description = "Name of the IAM user"
  value       = aws_iam_user.kvs_user.name
}

output "iam_user_arn" {
  description = "ARN of the IAM user"
  value       = aws_iam_user.kvs_user.arn
}

output "access_key_id" {
  description = "Access key ID for the IAM user"
  value       = aws_iam_access_key.kvs_access_key.id
  sensitive   = true
}

output "secret_access_key" {
  description = "Secret access key for the IAM user"
  value       = aws_iam_access_key.kvs_access_key.secret
  sensitive   = true
}

output "trust_anchor_arn" {
  description = "ARN of the IAM Roles Anywhere trust anchor"
  value       = var.enable_iam_roles_anywhere ? aws_rolesanywhere_trust_anchor.trust_anchor[0].arn : null
}

output "trust_anchor_id" {
  description = "ID of the IAM Roles Anywhere trust anchor"
  value       = var.enable_iam_roles_anywhere ? aws_rolesanywhere_trust_anchor.trust_anchor[0].id : null
}

output "iam_role_arn" {
  description = "ARN of the IAM role for IAM Roles Anywhere"
  value       = var.enable_iam_roles_anywhere ? aws_iam_role.kvs_role[0].arn : null
}

output "profile_arn" {
  description = "ARN of the IAM Roles Anywhere profile"
  value       = var.enable_iam_roles_anywhere ? aws_rolesanywhere_profile.profile[0].arn : null
}

output "profile_id" {
  description = "ID of the IAM Roles Anywhere profile"
  value       = var.enable_iam_roles_anywhere ? aws_rolesanywhere_profile.profile[0].id : null
}

output "roles_anywhere_enabled" {
  description = "Whether IAM Roles Anywhere is enabled"
  value       = var.enable_iam_roles_anywhere
}
