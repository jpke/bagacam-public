output "http_api_id" {
  description = "The ID of the HTTP API"
  value       = aws_apigatewayv2_api.http_api.id
}

output "http_api_endpoint" {
  description = "The endpoint URL of the HTTP API"
  value       = aws_apigatewayv2_stage.stage.invoke_url
}

output "http_api_execution_arn" {
  description = "The execution ARN of the HTTP API"
  value       = aws_apigatewayv2_api.http_api.execution_arn
}

output "stage_name" {
  description = "The name of the API Gateway stage"
  value       = aws_apigatewayv2_stage.stage.name
}

output "cloudwatch_log_group_name" {
  description = "The name of the CloudWatch log group for API Gateway logs"
  value       = aws_cloudwatch_log_group.api_logs.name
}

output "cloudwatch_log_group_arn" {
  description = "The ARN of the CloudWatch log group for API Gateway logs"
  value       = aws_cloudwatch_log_group.api_logs.arn
}

output "jwt_authorizer_id" {
  description = "The ID of the JWT authorizer for the HTTP API"
  value       = aws_apigatewayv2_authorizer.jwt.id
}

output "custom_domain_name_endpoint" {
  description = "The custom domain name for the API Gateway (if configured)"
  value       = var.custom_domain != null ? "https://${try(aws_apigatewayv2_domain_name.custom[0].domain_name, "")}" : null
}

output "custom_domain_target_domain_name" {
  description = "The target domain name for the custom domain (for DNS configuration)"
  value       = var.custom_domain != null ? aws_apigatewayv2_domain_name.custom[0].domain_name_configuration[0].target_domain_name : null
}

output "custom_domain_hosted_zone_id" {
  description = "The hosted zone ID for the custom domain (for DNS configuration)"
  value       = var.custom_domain != null ? aws_apigatewayv2_domain_name.custom[0].domain_name_configuration[0].hosted_zone_id : null
}

output "custom_domain_endpoint" {
  description = "The custom domain endpoint URL for the API Gateway (if configured)"
  value       = var.custom_domain != null ? "https://${aws_apigatewayv2_domain_name.custom[0].domain_name}" : null
}
