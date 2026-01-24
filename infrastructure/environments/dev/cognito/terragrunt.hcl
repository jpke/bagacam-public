# Terragrunt configuration for Cognito User Pool in dev environment

# Include the root terragrunt.hcl configuration
include {
  path = find_in_parent_folders("root.hcl")
}

# Decrypt secrets from SOPS-encrypted file
locals {
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  # Load sensitive values directly from SOPS-encrypted file
  secrets = yamldecode(sops_decrypt_file(find_in_parent_folders("secrets.auto.tfvars.sops.yaml")))

  # Get app name from root configuration
  root_config = read_terragrunt_config(find_in_parent_folders("root.hcl"))
  app_name    = local.root_config.inputs.app_name
  
  environment = local.env_vars.locals.environment
}

# This dependency ensures the SSM parameters are created before the Cognito resources
dependency "ssm" {
  config_path = "../ssm"
}

dependency "acm" {
  config_path = "../acm"
}

# Configure terraform module source
terraform {
  source = "${get_parent_terragrunt_dir()}/modules/cognito"
}

# Pass variables to the module
inputs = {
  # User Pool configuration
  user_pool_name = "${local.app_name}-${local.environment}"
  domain_prefix  = "${local.app_name}-${local.environment}"

  # Password and MFA settings
  password_minimum_length = 8
  require_symbols         = false
  enable_mfa              = false

  # User registration settings
  allow_admin_create_user_only = false # Enable self-registration

  # App client settings
  app_client_name = "${local.app_name}-${local.environment}-client"
  callback_urls = [
    "http://localhost:5173/callback",
    "http://localhost:5174/callback",
    "https://${local.secrets.domain}/callback"
  ]
  logout_urls = [
    "http://localhost:5173/",
    "http://localhost:5174/",
    "https://${local.secrets.domain}/"
  ]

  # Token validity
  refresh_token_validity = 30
  access_token_validity  = 60
  id_token_validity      = 60

  # Identity providers (Google only - no native Cognito accounts)
  supported_identity_providers = ["Google"]

  # Google Identity Provider
  google_client_id               = local.secrets.google_client_id
  google_client_secret_ssm_param = "/${local.app_name}/${local.environment}/google/client_secret"

  # Apple Identity Provider (disabled)
  # apple_client_id = local.secrets.apple_client_id
  # apple_team_id = local.secrets.apple_team_id
  # apple_key_id = local.secrets.apple_key_id
  # apple_private_key_ssm_param = "/${local.app_name}/${local.environment}/apple/client_secret"

  # Custom domain configuration
  custom_domain   = "auth.${local.secrets.domain}"
  certificate_arn = dependency.acm.outputs.certificate_arn

  # Parent domain configuration for Cognito validation
  parent_domain               = local.secrets.domain
  route53_zone_id            = local.secrets.domain_hosted_zone
  create_parent_domain_record = true # Creates temporary record for domain validation

  # Tags
  tags = {
    Environment = local.environment
    Service     = "authentication"
    ManagedBy   = "Terragrunt"
    Project     = local.app_name
  }
} 