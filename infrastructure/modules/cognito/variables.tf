variable "user_pool_name" {
  description = "The name of the Cognito User Pool"
  type        = string
}

variable "app_client_name" {
  description = "The name of the Cognito App Client"
  type        = string
  default     = null
}

variable "domain_prefix" {
  description = "The domain prefix for the Cognito User Pool domain"
  type        = string
}

variable "password_minimum_length" {
  description = "The minimum length of the password"
  type        = number
  default     = 8
}

variable "require_symbols" {
  description = "Whether symbols are required in the password"
  type        = bool
  default     = false
}

variable "enable_mfa" {
  description = "Whether MFA is enabled for the User Pool"
  type        = bool
  default     = false
}

variable "callback_urls" {
  description = "List of allowed callback URLs for the identity providers"
  type        = list(string)
  default     = []
}

variable "logout_urls" {
  description = "List of allowed logout URLs for the identity providers"
  type        = list(string)
  default     = []
}

variable "supported_identity_providers" {
  description = "List of supported identity providers for the app client"
  type        = list(string)
  default     = ["COGNITO"]
}

variable "refresh_token_validity" {
  description = "The refresh token validity in days"
  type        = number
  default     = 30
}

variable "access_token_validity" {
  description = "The access token validity in minutes"
  type        = number
  default     = 60
}

variable "id_token_validity" {
  description = "The ID token validity in minutes"
  type        = number
  default     = 60
}

variable "google_client_id" {
  description = "The client ID for Google identity provider"
  type        = string
  default     = ""
}

variable "google_client_secret_ssm_param" {
  description = "The SSM parameter name containing the Google client secret"
  type        = string
  default     = ""
}

variable "facebook_client_id" {
  description = "The client ID for Facebook identity provider"
  type        = string
  default     = ""
}

variable "facebook_client_secret_ssm_param" {
  description = "The SSM parameter name containing the Facebook client secret"
  type        = string
  default     = ""
}

variable "apple_client_id" {
  description = "The client ID (Services ID) for Sign in with Apple"
  type        = string
  default     = ""
}

variable "apple_team_id" {
  description = "The team ID for Sign in with Apple"
  type        = string
  default     = ""
}

variable "apple_key_id" {
  description = "The key ID for Sign in with Apple"
  type        = string
  default     = ""
}

variable "apple_private_key_ssm_param" {
  description = "The SSM parameter name containing the Apple private key"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable "pre_signup_lambda_arn" {
  description = "ARN of the Lambda function to use for pre sign-up trigger"
  type        = string
  default     = null
}

variable "allow_admin_create_user_only" {
  description = "Set to true to only allow administrators to create user profiles. Set to false if users can sign themselves up via an app."
  type        = bool
  default     = false
}

variable "custom_domain" {
  description = "Custom domain name for the Cognito User Pool (e.g., auth.example.com). If not provided, will use Cognito domain."
  type        = string
  default     = null
}

variable "certificate_arn" {
  description = "ARN of the SSL certificate for the custom domain. Required when using custom_domain."
  type        = string
  default     = null
}

variable "parent_domain" {
  description = "Parent domain name (e.g., example.com) that needs an A record for Cognito custom domain validation"
  type        = string
  default     = null
}

variable "route53_zone_id" {
  description = "Route53 hosted zone ID for creating DNS records"
  type        = string
  default     = null
}

variable "create_parent_domain_record" {
  description = "Whether to create a temporary A record for the parent domain to satisfy Cognito's domain validation"
  type        = bool
  default     = false
}
