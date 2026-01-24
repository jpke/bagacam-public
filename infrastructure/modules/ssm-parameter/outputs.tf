output "name" {
  description = "The name of the SSM parameter"
  value       = aws_ssm_parameter.this.name
}

output "arn" {
  description = "The ARN of the SSM parameter"
  value       = aws_ssm_parameter.this.arn
}

output "version" {
  description = "The current version of the SSM parameter"
  value       = aws_ssm_parameter.this.version
} 