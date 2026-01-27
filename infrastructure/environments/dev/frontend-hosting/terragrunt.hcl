include {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_vars    = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  environment = local.env_vars.locals.environment

  # Get app name from root configuration
  root_config = read_terragrunt_config(find_in_parent_folders("root.hcl"))
  app_name    = local.root_config.inputs.app_name

  # Load sensitive values directly from SOPS-encrypted file
  secrets = yamldecode(sops_decrypt_file(find_in_parent_folders("secrets.auto.tfvars.sops.yaml")))
}

# Dependencies
dependency "cognito" {
  config_path = "../cognito"
}

dependency "apigateway_http" {
  config_path = "../api_gw/apigateway_http"
}

dependency "acm" {
  config_path = "../acm"
}

terraform {
  source = "${get_parent_terragrunt_dir()}/modules//frontend-hosting"
}

inputs = {
  project_name = local.app_name
  environment  = local.environment

  # Source directory for CodeBuild (our frontend is in /app, not /frontend)
  source_directory = "app"

  # GitHub configuration
  github_connection_arn = local.secrets.github_connection_arn
  github_repository     = local.secrets.github_repository
  github_branch         = "main"

  # Custom domain configuration
  custom_domain     = local.secrets.domain
  custom_domain_www = false
  route53_zone_id   = local.secrets.domain_hosted_zone
  certificate_arn   = dependency.acm.outputs.certificate_arn

  # Environment variables for the frontend build
  environment_variables = {
    VITE_AWS_REGION           = local.env_vars.locals.aws_region
    VITE_COGNITO_USER_POOL_ID = dependency.cognito.outputs.user_pool_id
    VITE_COGNITO_CLIENT_ID    = dependency.cognito.outputs.app_client_id
    VITE_API_ENDPOINT         = dependency.apigateway_http.outputs.custom_domain_name_endpoint
    VITE_COGNITO_DOMAIN       = dependency.cognito.outputs.user_pool_domain_url
    VITE_CALLBACK_URL         = "https://${local.secrets.domain}/callback"
    VITE_LOGOUT_URL           = "https://${local.secrets.domain}/"
    VITE_KVS_STREAM_NAME      = local.secrets.kvs_stream_name
    # VITE_STRIPE_PUBLIC_KEY    = local.secrets.stripe_public_key
  }

  log_retention_days = 30

  tags = {
    Environment = local.environment
    Service     = "frontend"
    ManagedBy   = "terragrunt"
    Project     = local.app_name
  }
} 