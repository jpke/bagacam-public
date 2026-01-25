include {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_vars    = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  environment = local.env_vars.locals.environment

  # Get app name from root configuration
  root_config = read_terragrunt_config(find_in_parent_folders("root.hcl"))
  app_name    = local.root_config.inputs.app_name

  # Load sensitive values from SOPS-encrypted file
  secrets = yamldecode(sops_decrypt_file(find_in_parent_folders("secrets.auto.tfvars.sops.yaml")))

  # Define paths for Lambda source and build artifacts
  lambda_src_path  = "${get_parent_terragrunt_dir()}/../backend/src/handlers/get_kvs_streaming_session_url"
  lambda_dist_path = "${get_parent_terragrunt_dir()}/../backend/dist"
  lambda_zip_path  = "${local.lambda_dist_path}/get_kvs_streaming_session_url.zip"

  kvs_stream = {
    stream_name = "raspberry-pi-stream"
    stream_arn  = local.secrets.kvs_stream_arn
  }
}

# dependency "kvs_stream" {
#   config_path = "../kvs_default_stream"
# }

terraform {
  source = "${get_parent_terragrunt_dir()}/modules//lambda"
}

inputs = {
  function_name = "${local.app_name}-${local.environment}-get-kvs-url"
  description   = "Lambda function to get KVS streaming session URLs"
  handler       = "main.handler"
  runtime       = "python3.10"

  # Lambda deployment package configuration
  filename         = local.lambda_zip_path
  source_code_hash = fileexists(local.lambda_zip_path) ? filebase64sha256(local.lambda_zip_path) : "not-yet-created"

  # Enable local build with source directory
  local_build_enabled = true
  source_dir          = local.lambda_src_path

  # Configuration
  memory_size  = 256
  timeout      = 30
  architecture = "arm64"

  environment_variables = {
    # DEFAULT_KVS_STREAM_NAME = dependency.kvs_stream.outputs.stream_name
    DEFAULT_KVS_STREAM_NAME = local.kvs_stream.stream_name
    # CORS: Restrict to allowed origins only (comma-separated list)
    # This prevents cross-origin requests from unauthorized domains
    ALLOWED_ORIGINS = "https://${local.secrets.domain}"
  }

  policy_statements = [
    {
      Effect = "Allow"
      Action = [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ]
      Resource  = ["arn:aws:logs:*:*:*"]
      Condition = {}
    },
    {
      Effect = "Allow"
      Action = [
        "kinesisvideo:GetDataEndpoint",
        "kinesisvideo:GetHLSStreamingSessionURL",
        "kinesisvideo:GetDASHStreamingSessionURL"
      ]
      Resource = [
        # dependency.kvs_stream.outputs.stream_arn
        local.kvs_stream.stream_arn
      ]
      Condition = {}
    }
  ]

  # Log retention
  log_retention_days = 14

  tags = {
    Environment = local.environment
    Service     = "api"
    Function    = "get-kvs-url"
    ManagedBy   = "terragrunt"
    Project     = local.app_name
  }
} 