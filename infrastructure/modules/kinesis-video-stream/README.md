# Kinesis Video Stream Module

This Terraform module creates an AWS Kinesis Video Stream with IAM user and IAM Roles Anywhere support for secure video streaming from edge devices like Raspberry Pi.

## Features

- Creates a Kinesis Video Stream with configurable retention
- IAM user with access keys (legacy approach)
- IAM Roles Anywhere support for certificate-based authentication (modern approach)
- Configurable device name and media type
- Supports custom tags

## Usage

```hcl
module "kvs_stream" {
  source = "../../modules/kinesis-video-stream"

  stream_name          = "my-video-stream"
  iam_user_name        = "my-kvs-producer"
  data_retention_hours = 72

  # IAM Roles Anywhere (optional but recommended)
  enable_iam_roles_anywhere = true
  ca_certificate_pem        = file("ca-cert.pem")
  certificate_common_name   = "my-device-client"
  session_duration_seconds  = 3600

  tags = {
    Environment = "dev"
    Project     = "my-app"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| stream_name | Name of the Kinesis Video Stream | `string` | n/a | yes |
| iam_user_name | Name of the IAM user for the KVS producer | `string` | n/a | yes |
| data_retention_hours | Data retention period in hours | `number` | `24` | no |
| device_name | Name of the device producing the stream | `string` | `"default-device"` | no |
| media_type | Media type for the stream | `string` | `"video/h264"` | no |
| enable_iam_roles_anywhere | Enable IAM Roles Anywhere | `bool` | `false` | no |
| ca_certificate_pem | PEM-encoded CA certificate | `string` | `""` | no |
| certificate_common_name | CN expected in the client certificate | `string` | `""` | no |
| session_duration_seconds | Duration for temporary credentials | `number` | `3600` | no |
| tags | Tags to apply to resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| stream_arn | ARN of the Kinesis Video Stream |
| stream_name | Name of the Kinesis Video Stream |
| iam_user_name | Name of the IAM user |
| iam_user_arn | ARN of the IAM user |
| access_key_id | Access key ID (sensitive) |
| secret_access_key | Secret access key (sensitive) |
| trust_anchor_arn | ARN of the IAM Roles Anywhere trust anchor |
| iam_role_arn | ARN of the IAM role for Roles Anywhere |
| profile_arn | ARN of the IAM Roles Anywhere profile |
| profile_id | ID of the IAM Roles Anywhere profile |

## IAM Roles Anywhere

For edge devices, IAM Roles Anywhere provides a more secure alternative to long-lived access keys. It uses X.509 certificates to obtain temporary AWS credentials.

See the [AWS IAM Roles Anywhere documentation](https://docs.aws.amazon.com/rolesanywhere/latest/userguide/introduction.html) for setup details.
