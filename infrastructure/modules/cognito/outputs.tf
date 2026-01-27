# Get current AWS region
data "aws_region" "current" {}

output "user_pool_id" {
  description = "The ID of the Cognito User Pool"
  value       = aws_cognito_user_pool.main.id
}

output "user_pool_arn" {
  description = "The ARN of the Cognito User Pool"
  value       = aws_cognito_user_pool.main.arn
}

output "app_client_id" {
  description = "The ID of the Cognito App Client"
  value       = aws_cognito_user_pool_client.main.id
}

output "user_pool_domain" {
  description = "The domain name of the Cognito User Pool"
  value       = length(aws_cognito_user_pool_domain.custom) > 0 ? aws_cognito_user_pool_domain.custom[0].domain : aws_cognito_user_pool_domain.main[0].domain
}

output "user_pool_domain_url" {
  description = "The full domain name for Amplify OAuth configuration"
  value       = length(aws_cognito_user_pool_domain.custom) > 0 ? aws_cognito_user_pool_domain.custom[0].domain : "${aws_cognito_user_pool_domain.main[0].domain}.auth.${data.aws_region.current.name}.amazoncognito.com"
}

output "user_pool_endpoint" {
  description = "The endpoint URL of the Cognito User Pool"
  value       = aws_cognito_user_pool.main.endpoint
}

output "admin_group_name" {
  description = "The name of the admin group"
  value       = aws_cognito_user_group.admin_group.name
}

output "users_group_name" {
  description = "The name of the users group"
  value       = aws_cognito_user_group.users_group.name
}

output "google_identity_provider_name" {
  description = "The name of the Google identity provider"
  value       = length(aws_cognito_identity_provider.google) > 0 ? aws_cognito_identity_provider.google[0].provider_name : null
}

output "facebook_identity_provider_name" {
  description = "The name of the Facebook identity provider"
  value       = length(aws_cognito_identity_provider.facebook) > 0 ? aws_cognito_identity_provider.facebook[0].provider_name : null
}

output "apple_identity_provider_name" {
  description = "The name of the Apple identity provider"
  value       = length(aws_cognito_identity_provider.apple) > 0 ? aws_cognito_identity_provider.apple[0].provider_name : null
}

output "custom_domain_cloudfront_distribution_domain_name" {
  description = "The CloudFront distribution domain name for the custom domain (if using custom domain)"
  value       = length(aws_cognito_user_pool_domain.custom) > 0 ? aws_cognito_user_pool_domain.custom[0].cloudfront_distribution : null
}

output "custom_domain_cloudfront_distribution_zone_id" {
  description = "The CloudFront distribution zone ID for the custom domain (if using custom domain)"
  value       = length(aws_cognito_user_pool_domain.custom) > 0 ? aws_cognito_user_pool_domain.custom[0].cloudfront_distribution_zone_id : null
}
