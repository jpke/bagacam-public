# AWS Cognito User Pool Terraform Module

This module creates AWS Cognito resources for authentication in a serverless application, including:

- User Pool with customizable password policies and MFA settings
- App Client configured for web applications
- User Pool Domain
- User Groups ("Admins" and "Users")
- Identity Providers for social login (Google, Facebook, Apple - optional)

## Features

- Email/password authentication with configurable password policies
- Optional MFA support
- Social login integration with Google, Facebook, and Apple (Apple optional)
- User groups for role-based access control
- Token configuration with customizable validity periods

## Usage

```hcl
module "cognito" {
  source = "../../../modules/cognito"

  user_pool_name = "my-app-user-pool"
  domain_prefix  = "my-app-auth"
  
  # App client configuration
  callback_urls = ["https://example.com/callback"]
  logout_urls   = ["https://example.com/logout"]
  
  # Social login configuration
  supported_identity_providers = ["COGNITO", "Google", "Facebook"]
  
  # Social provider details
  google_client_id              = "google-client-id"
  google_client_secret_ssm_param = "/my-app/google/client-secret"
  
  facebook_client_id              = "facebook-client-id"
  facebook_client_secret_ssm_param = "/my-app/facebook/client-secret"
  
  # Apple Sign-In (optional - disabled by default due to cost)
  # apple_client_id              = "apple-client-id"
  # apple_team_id                = "apple-team-id"
  # apple_key_id                 = "apple-key-id"
  # apple_private_key_ssm_param  = "/my-app/apple/private-key"
  
  # Optional settings
  enable_mfa = true
  password_minimum_length = 10
  require_symbols = true
  
  tags = {
    Environment = "dev"
    Project     = "my-app"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| user_pool_name | The name of the Cognito User Pool | `string` | n/a | yes |
| app_client_name | The name of the Cognito App Client | `string` | `null` | no |
| domain_prefix | The domain prefix for the Cognito User Pool domain | `string` | n/a | yes |
| password_minimum_length | The minimum length of the password | `number` | `8` | no |
| require_symbols | Whether symbols are required in the password | `bool` | `false` | no |
| enable_mfa | Whether MFA is enabled for the User Pool | `bool` | `false` | no |
| callback_urls | List of allowed callback URLs for the identity providers | `list(string)` | `[]` | no |
| logout_urls | List of allowed logout URLs for the identity providers | `list(string)` | `[]` | no |
| supported_identity_providers | List of supported identity providers for the app client | `list(string)` | `["COGNITO"]` | no |
| refresh_token_validity | The refresh token validity in days | `number` | `30` | no |
| access_token_validity | The access token validity in minutes | `number` | `60` | no |
| id_token_validity | The ID token validity in minutes | `number` | `60` | no |
| google_client_id | The client ID for Google identity provider | `string` | `""` | no |
| google_client_secret_ssm_param | The SSM parameter name containing the Google client secret | `string` | `""` | no |
| facebook_client_id | The client ID for Facebook identity provider | `string` | `""` | no |
| facebook_client_secret_ssm_param | The SSM parameter name containing the Facebook client secret | `string` | `""` | no |
| apple_client_id | The client ID (Services ID) for Sign in with Apple | `string` | `""` | no |
| apple_team_id | The team ID for Sign in with Apple | `string` | `""` | no |
| apple_key_id | The key ID for Sign in with Apple | `string` | `""` | no |
| apple_private_key_ssm_param | The SSM parameter name containing the Apple private key | `string` | `""` | no |
| tags | Tags to apply to resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| user_pool_id | The ID of the Cognito User Pool |
| user_pool_arn | The ARN of the Cognito User Pool |
| app_client_id | The ID of the Cognito App Client |
| user_pool_domain | The domain name of the Cognito User Pool |
| user_pool_endpoint | The endpoint URL of the Cognito User Pool |
| admin_group_name | The name of the admin group |
| users_group_name | The name of the users group |
| google_identity_provider_name | The name of the Google identity provider |
| facebook_identity_provider_name | The name of the Facebook identity provider |
| apple_identity_provider_name | The name of the Apple identity provider | 