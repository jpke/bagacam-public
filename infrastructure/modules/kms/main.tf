resource "aws_kms_key" "s3" {
  description             = "Customer-managed KMS key for S3 bucket encryption."
  enable_key_rotation     = true
  deletion_window_in_days = 7
  policy                  = var.key_policy
  tags                    = var.tags
}

resource "aws_kms_alias" "s3" {
  name          = var.alias
  target_key_id = aws_kms_key.s3.key_id
}
