# Kinesis Video Stream Module

This Terraform module creates an AWS Kinesis Video Stream for video streaming capabilities.

## Features

- Creates a Kinesis Video Stream with configurable retention
- Sets up CloudWatch logging for the stream
- Configurable device name and media type
- Supports custom tags

## Usage

```hcl
module "kvs_stream" {
  source = "../../modules/kinesis-video-stream"

  stream_name           = "my-video-stream"
  data_retention_hours  = 24
  device_name          = "camera-01"
  media_type           = "video/h264"
  log_retention_days   = 30

  tags = {
    Environment = "dev"
    Project     = "baseline-app"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| stream_name | Name of the Kinesis Video Stream | `string` | n/a | yes |
| data_retention_hours | Data retention period in hours for the stream | `number` | `24` | no |
| device_name | Name of the device producing the stream | `string` | `"default-device"` | no |
| media_type | Media type for the stream | `string` | `"video/h264"` | no |
| log_retention_days | CloudWatch log retention in days | `number` | `30` | no |
| tags | Tags to apply to resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| stream_arn | ARN of the Kinesis Video Stream |
| stream_name | Name of the Kinesis Video Stream |
| stream_creation_time | Creation time of the Kinesis Video Stream |
| stream_version | Version of the Kinesis Video Stream |

## Requirements

- AWS Provider >= 4.0
- Terraform >= 1.0

## Permissions Required

The following IAM permissions are required to use this module:

- `kinesisvideo:CreateStream`
- `kinesisvideo:DescribeStream`
- `kinesisvideo:TagStream`
- `logs:CreateLogGroup`
- `logs:PutRetentionPolicy`

## Testing the Stream

To test the stream, you can use the AWS KVS GStreamer plugin or the AWS SDK. Here's an example using the GStreamer plugin:

```bash
# Install GStreamer and the KVS plugin
# Then send a test stream:
gst-launch-1.0 videotestsrc ! videoconvert ! x264enc bframes=0 key-int-max=45 bitrate=500 ! h264parse ! kvssink stream-name="my-video-stream" access-key="YOUR_ACCESS_KEY" secret-key="YOUR_SECRET_KEY" aws-region="us-east-1"
```

For more information, see the [AWS Kinesis Video Streams documentation](https://docs.aws.amazon.com/kinesisvideostreams/). 