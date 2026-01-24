/**
 * API Gateway REST API Terraform Module Outputs
 */

output "api_id" {
  description = "The ID of the API Gateway REST API"
  value       = aws_api_gateway_rest_api.api.id
}

output "api_name" {
  description = "The name of the API Gateway REST API"
  value       = aws_api_gateway_rest_api.api.name
}

output "api_endpoint" {
  description = "The URL of the API Gateway REST API"
  value       = "${aws_api_gateway_deployment.deployment.invoke_url}${aws_api_gateway_stage.stage.stage_name}"
}

output "execution_arn" {
  description = "The execution ARN of the API Gateway REST API (used for Lambda permissions)"
  value       = aws_api_gateway_rest_api.api.execution_arn
}

output "root_resource_id" {
  description = "The ID of the API Gateway root resource"
  value       = aws_api_gateway_rest_api.api.root_resource_id
}

output "v1_resource_id" {
  description = "The ID of the API Gateway /v1 resource (if created)"
  value       = var.create_version_path ? aws_api_gateway_resource.v1[0].id : null
}

output "cognito_authorizer_id" {
  description = "The ID of the Cognito user pools authorizer"
  value       = aws_api_gateway_authorizer.cognito.id
}

output "stage_name" {
  description = "The name of the API Gateway stage"
  value       = aws_api_gateway_stage.stage.stage_name
}

output "cloudwatch_log_group_name" {
  description = "The name of the CloudWatch log group for API Gateway logs"
  value       = aws_cloudwatch_log_group.api_logs.name
}

output "cloudwatch_log_group_arn" {
  description = "The ARN of the CloudWatch log group for API Gateway logs"
  value       = aws_cloudwatch_log_group.api_logs.arn
} 
