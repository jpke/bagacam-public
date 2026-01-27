terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.0"
    }
  }
}

# Create the Cognito User Pool
resource "aws_cognito_user_pool" "main" {
  name = var.user_pool_name

  # Admin create user configuration
  admin_create_user_config {
    allow_admin_create_user_only = var.allow_admin_create_user_only
  }

  # Username configuration
  username_configuration {
    case_sensitive = false
  }

  # Use email as the username attribute
  username_attributes = ["email"]

  # Automatically verify email address
  auto_verified_attributes = ["email"]

  # Email verification template
  verification_message_template {
    default_email_option = "CONFIRM_WITH_CODE"
  }

  # Password policy
  password_policy {
    minimum_length                   = var.password_minimum_length
    require_lowercase                = true
    require_numbers                  = true
    require_symbols                  = var.require_symbols
    require_uppercase                = true
    temporary_password_validity_days = 7
  }

  # MFA configuration
  mfa_configuration = var.enable_mfa ? "OPTIONAL" : "OFF"

  # Email configuration
  email_configuration {
    email_sending_account = "COGNITO_DEFAULT"
  }

  # Account recovery configuration
  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  # Advanced security features
  user_pool_add_ons {
    advanced_security_mode = "OFF"
  }

  # Lambda triggers
  dynamic "lambda_config" {
    for_each = var.pre_signup_lambda_arn != null ? [1] : []
    content {
      pre_sign_up = var.pre_signup_lambda_arn
    }
  }

  # Tags
  tags = var.tags
}

# Create a domain for the User Pool (Cognito domain)
resource "aws_cognito_user_pool_domain" "main" {
  count        = var.custom_domain == null ? 1 : 0
  domain       = var.domain_prefix
  user_pool_id = aws_cognito_user_pool.main.id
}

# Create a temporary A record for the parent domain for Cognito domain validation
# This will need to be updated later to point to the frontend CloudFront distribution
resource "aws_route53_record" "parent_domain_temp" {
  count   = var.create_parent_domain_record && var.parent_domain != null && var.route53_zone_id != null ? 1 : 0
  zone_id = var.route53_zone_id
  name    = var.parent_domain
  type    = "A"
  ttl     = 300
  records = ["127.0.0.1"] # Temporary IP that satisfies domain validation

  # This is a temporary record that will need to be updated to point to CloudFront
  lifecycle {
    create_before_destroy = true
    # Ignore changes to this record after creation since frontend-hosting module will manage it
    ignore_changes = [
      alias,
      records,
      ttl
    ]
  }
}

# Create a custom domain for the User Pool
resource "aws_cognito_user_pool_domain" "custom" {
  count           = var.custom_domain != null ? 1 : 0
  domain          = var.custom_domain
  certificate_arn = var.certificate_arn
  user_pool_id    = aws_cognito_user_pool.main.id

  # Ensure the parent domain exists before creating the custom domain
  depends_on = [aws_route53_record.parent_domain_temp]
}

# Create Route53 alias record for the custom domain
resource "aws_route53_record" "custom_domain_alias" {
  count   = var.custom_domain != null && var.route53_zone_id != null ? 1 : 0
  zone_id = var.route53_zone_id
  name    = var.custom_domain
  type    = "A"

  alias {
    name                   = aws_cognito_user_pool_domain.custom[0].cloudfront_distribution
    zone_id                = aws_cognito_user_pool_domain.custom[0].cloudfront_distribution_zone_id
    evaluate_target_health = false
  }

  depends_on = [aws_cognito_user_pool_domain.custom]
}

# Create the App Client for the React frontend
resource "aws_cognito_user_pool_client" "main" {
  name         = var.app_client_name != null ? var.app_client_name : "${var.user_pool_name}-client"
  user_pool_id = aws_cognito_user_pool.main.id

  # Don't generate a client secret for web apps
  generate_secret = false

  # OAuth configuration
  allowed_oauth_flows                  = ["code", "implicit"]
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_scopes                 = ["email", "openid", "profile", "aws.cognito.signin.user.admin"]
  callback_urls                        = var.callback_urls
  logout_urls                          = var.logout_urls

  # Token configuration
  refresh_token_validity = var.refresh_token_validity
  access_token_validity  = var.access_token_validity
  id_token_validity      = var.id_token_validity
  token_validity_units {
    access_token  = "minutes"
    id_token      = "minutes"
    refresh_token = "days"
  }

  # Authentication flows
  explicit_auth_flows = [
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_USER_SRP_AUTH",
    "ALLOW_USER_PASSWORD_AUTH"
  ]

  # Prevent user existence errors
  prevent_user_existence_errors = "ENABLED"

  # Enable token revocation
  enable_token_revocation = true

  # Support identity providers
  supported_identity_providers = var.supported_identity_providers
}

# Create Admin Group
resource "aws_cognito_user_group" "admin_group" {
  name         = "Admins"
  user_pool_id = aws_cognito_user_pool.main.id
  description  = "Administrators group with full access"
  precedence   = 1
}

# Create Users Group
resource "aws_cognito_user_group" "users_group" {
  name         = "Users"
  user_pool_id = aws_cognito_user_pool.main.id
  description  = "Regular users with standard access"
  precedence   = 5
}

# Google Identity Provider (if enabled)
resource "aws_cognito_identity_provider" "google" {
  count         = contains(var.supported_identity_providers, "Google") ? 1 : 0
  user_pool_id  = aws_cognito_user_pool.main.id
  provider_name = "Google"
  provider_type = "Google"

  provider_details = {
    client_id                     = var.google_client_id
    client_secret                 = data.aws_ssm_parameter.google_client_secret[0].value
    authorize_scopes              = "email profile openid"
    authorize_url                 = "https://accounts.google.com/o/oauth2/v2/auth"
    token_url                     = "https://www.googleapis.com/oauth2/v4/token"
    attributes_url                = "https://people.googleapis.com/v1/people/me?personFields="
    attributes_url_add_attributes = "true"
    oidc_issuer                   = "https://accounts.google.com"
    token_request_method          = "POST"
  }

  attribute_mapping = {
    email       = "email"
    username    = "sub"
    given_name  = "given_name"
    family_name = "family_name"
  }
}

# Facebook Identity Provider (if enabled)
resource "aws_cognito_identity_provider" "facebook" {
  count         = contains(var.supported_identity_providers, "Facebook") ? 1 : 0
  user_pool_id  = aws_cognito_user_pool.main.id
  provider_name = "Facebook"
  provider_type = "Facebook"

  provider_details = {
    client_id                     = var.facebook_client_id
    client_secret                 = data.aws_ssm_parameter.facebook_client_secret[0].value
    authorize_scopes              = "email public_profile"
    authorize_url                 = "https://www.facebook.com/v21.0/dialog/oauth"
    token_url                     = "https://graph.facebook.com/v21.0/oauth/access_token"
    attributes_url                = "https://graph.facebook.com/v21.0/me?fields="
    attributes_url_add_attributes = "true"
    token_request_method          = "GET"
  }

  attribute_mapping = {
    email    = "email"
    username = "id"
    name     = "name"
  }
}

# Apple Identity Provider (if enabled)
resource "aws_cognito_identity_provider" "apple" {
  count         = contains(var.supported_identity_providers, "SignInWithApple") ? 1 : 0
  user_pool_id  = aws_cognito_user_pool.main.id
  provider_name = "SignInWithApple"
  provider_type = "SignInWithApple"

  provider_details = {
    client_id                     = var.apple_client_id
    team_id                       = var.apple_team_id
    key_id                        = var.apple_key_id
    private_key                   = data.aws_ssm_parameter.apple_private_key[0].value
    authorize_scopes              = "email name"
    authorize_url                 = "https://appleid.apple.com/auth/authorize"
    token_url                     = "https://appleid.apple.com/auth/token"
    attributes_url_add_attributes = "false"
    oidc_issuer                   = "https://appleid.apple.com"
    token_request_method          = "POST"
  }

  attribute_mapping = {
    email    = "email"
    username = "sub"
    name     = "name"
  }

  # Ignore changes to provider_details since AWS doesn't return the private key
  # This prevents Terraform from constantly detecting changes to the private key
  lifecycle {
    ignore_changes = [provider_details]
  }
}

# Fetch social provider secrets from SSM Parameter Store
data "aws_ssm_parameter" "google_client_secret" {
  count = contains(var.supported_identity_providers, "Google") ? 1 : 0
  name  = var.google_client_secret_ssm_param
}

data "aws_ssm_parameter" "facebook_client_secret" {
  count = contains(var.supported_identity_providers, "Facebook") ? 1 : 0
  name  = var.facebook_client_secret_ssm_param
}

data "aws_ssm_parameter" "apple_private_key" {
  count = contains(var.supported_identity_providers, "SignInWithApple") ? 1 : 0
  name  = var.apple_private_key_ssm_param
}

# Lambda permission for Cognito to invoke pre sign-up trigger
resource "aws_lambda_permission" "cognito_pre_signup" {
  count         = var.pre_signup_lambda_arn != null ? 1 : 0
  statement_id  = "AllowCognitoPreSignupInvoke"
  action        = "lambda:InvokeFunction"
  function_name = var.pre_signup_lambda_arn
  principal     = "cognito-idp.amazonaws.com"
  source_arn    = aws_cognito_user_pool.main.arn
}
