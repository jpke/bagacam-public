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

terraform {
  source = "${get_parent_terragrunt_dir()}/modules//apigateway-http"
}

# Dependencies
dependency "cognito" {
  config_path = "../../cognito"
}

dependency "lambda_health" {
  config_path = "../../lambda/lambda_health"
}

dependency "acm" {
  config_path = "../../acm"
}

inputs = {
  api_name    = "${local.app_name}-${local.environment}-http-api"
  description = "HTTP API Gateway for ${local.app_name}"
  stage_name  = local.environment

  # CORS configuration
  cors_allowed_origins   = ["*"]
  cors_allowed_methods   = ["GET", "POST", "PUT", "DELETE", "PATCH", "OPTIONS"]
  cors_allowed_headers   = ["Content-Type", "X-Amz-Date", "Authorization", "X-Api-Key", "X-Amz-Security-Token", "X-Amz-User-Agent", "X-Amz-Content-Sha256", "X-Amz-Target", "Accept", "Accept-Encoding", "Accept-Language", "Cache-Control", "Connection", "Host", "Origin", "Referer", "User-Agent"]
  cors_expose_headers    = []
  cors_max_age           = 86400
  cors_allow_credentials = false

  log_retention_days = 30

  jwt_issuer   = "https://cognito-idp.us-east-1.amazonaws.com/${dependency.cognito.outputs.user_pool_id}"
  jwt_audience = [dependency.cognito.outputs.app_client_id]

  # Custom domain configuration
  custom_domain   = "api.${local.secrets.domain}"
  certificate_arn = dependency.acm.outputs.certificate_arn
  route53_zone_id = local.secrets.domain_hosted_zone

  routes = [
    {
      route_key            = "GET /health"
      lambda_invoke_arn    = dependency.lambda_health.outputs.function_invoke_arn
      lambda_function_name = dependency.lambda_health.outputs.function_name
    }
  ]

  tags = {
    Environment = local.environment
    Service     = "api"
    ManagedBy   = "terragrunt"
    Project     = local.app_name
  }
} 