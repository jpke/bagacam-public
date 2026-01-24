output "bucket_name" {
  description = "The name of the S3 bucket."
  value       = aws_s3_bucket.this.bucket
}

output "bucket_arn" {
  description = "The ARN of the S3 bucket."
  value       = aws_s3_bucket.this.arn
}

output "bucket_id" {
  description = "The ID of the S3 bucket."
  value       = aws_s3_bucket.this.id
}

output "kms_key_arn" {
  description = "The ARN of the KMS key used for bucket encryption (custom or default)."
  value       = var.kms_key_arn != null ? var.kms_key_arn : data.aws_kms_alias.s3_default.target_key_arn
}

