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

output "stream_version" {
  description = "Version of the Kinesis Video Stream"
  value       = aws_kinesis_video_stream.stream.version
} 
