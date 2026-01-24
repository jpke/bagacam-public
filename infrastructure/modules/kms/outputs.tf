output "key_arn" {
  description = "The ARN of the KMS key."
  value       = aws_kms_key.s3.arn
}

output "alias_name" {
  description = "The alias name for the KMS key."
  value       = aws_kms_alias.s3.name
}
