/**
 * Kinesis Video Stream Terraform Module
 *
 * This module creates an AWS Kinesis Video Stream with IAM user and
 * IAM Roles Anywhere support for Raspberry Pi streaming.
 */

# Kinesis Video Stream
resource "aws_kinesis_video_stream" "stream" {
  name                    = var.stream_name
  data_retention_in_hours = var.data_retention_hours

  device_name = var.device_name
  media_type  = var.media_type

  tags = merge(var.tags, {
    Name    = var.stream_name
    Purpose = "RaspberryPi Video Streaming"
  })
}

# IAM policy for KVS producer
resource "aws_iam_policy" "kvs_producer_policy" {
  name        = "${var.iam_user_name}-kvs-producer-policy"
  description = "Policy for Raspberry Pi to produce video streams to KVS"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "kinesisvideo:PutMedia",
          "kinesisvideo:DescribeStream",
          "kinesisvideo:GetDataEndpoint",
          "kinesisvideo:TagStream"
        ]
        Resource = aws_kinesis_video_stream.stream.arn
      },
      {
        Effect = "Allow"
        Action = [
          "kinesisvideo:ListStreams"
        ]
        Resource = "*"
      }
    ]
  })

  tags = merge(var.tags, {
    Name    = "${var.iam_user_name}-kvs-producer-policy"
    Purpose = "RaspberryPi KVS Producer"
  })
}

# IAM user for KVS producer (legacy approach)
resource "aws_iam_user" "kvs_user" {
  name = var.iam_user_name
  path = "/"

  tags = merge(var.tags, {
    Name    = var.iam_user_name
    Purpose = "RaspberryPi KVS Producer"
  })
}

# Attach policy to user
resource "aws_iam_user_policy_attachment" "kvs_policy_attachment" {
  user       = aws_iam_user.kvs_user.name
  policy_arn = aws_iam_policy.kvs_producer_policy.arn
}

# Access key for IAM user (legacy approach)
resource "aws_iam_access_key" "kvs_access_key" {
  user = aws_iam_user.kvs_user.name
}

# IAM Roles Anywhere setup (modern approach)
# Trust anchor for IAM Roles Anywhere
resource "aws_rolesanywhere_trust_anchor" "trust_anchor" {
  count = var.enable_iam_roles_anywhere ? 1 : 0

  name    = "${var.stream_name}-trust-anchor"
  enabled = true

  source {
    source_type = "CERTIFICATE_BUNDLE"
    source_data {
      x509_certificate_data = var.ca_certificate_pem
    }
  }

  tags = merge(var.tags, {
    Name    = "${var.stream_name}-trust-anchor"
    Purpose = "RaspberryPi KVS Producer Certificate Trust"
  })
}

# IAM role for IAM Roles Anywhere
resource "aws_iam_role" "kvs_role" {
  count = var.enable_iam_roles_anywhere ? 1 : 0

  name = "${var.iam_user_name}-kvs-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "rolesanywhere.amazonaws.com"
        }
        Action = [
          "sts:AssumeRole",
          "sts:SetSourceIdentity",
          "sts:TagSession"
        ]
        Condition = {
          StringEquals = {
            "aws:PrincipalTag/x509Subject/CN" = var.certificate_common_name
          }
        }
      }
    ]
  })

  tags = merge(var.tags, {
    Name    = "${var.iam_user_name}-kvs-role"
    Purpose = "RaspberryPi KVS Producer Role"
  })
}

# Attach policy to role
resource "aws_iam_role_policy_attachment" "kvs_role_policy_attachment" {
  count      = var.enable_iam_roles_anywhere ? 1 : 0
  role       = aws_iam_role.kvs_role[0].name
  policy_arn = aws_iam_policy.kvs_producer_policy.arn
}

# IAM Roles Anywhere profile
resource "aws_rolesanywhere_profile" "profile" {
  count = var.enable_iam_roles_anywhere ? 1 : 0

  name      = "${var.stream_name}-profile"
  enabled   = true
  role_arns = [aws_iam_role.kvs_role[0].arn]

  duration_seconds = var.session_duration_seconds

  tags = merge(var.tags, {
    Name    = "${var.stream_name}-profile"
    Purpose = "RaspberryPi KVS Producer Profile"
  })
}
