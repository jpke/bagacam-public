/**
 * Kinesis Video Stream Terraform Module
 * 
 * This module creates an AWS Kinesis Video Stream for video streaming capabilities.
 */

resource "aws_kinesis_video_stream" "stream" {
  name                    = var.stream_name
  data_retention_in_hours = var.data_retention_hours

  device_name = var.device_name
  media_type  = var.media_type

  tags = var.tags
}

# CloudWatch log group for KVS
resource "aws_cloudwatch_log_group" "kvs_log_group" {
  name              = "/aws/kinesisvideo/${var.stream_name}"
  retention_in_days = var.log_retention_days

  tags = var.tags
}
