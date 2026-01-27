# Root terragrunt configuration
# This defines the S3 remote state backend configuration that will be inherited by all child configurations

# Load configuration from YAML files
locals {
  # Get the root infrastructure directory
  root_dir = get_parent_terragrunt_dir()
  
  # Load base configuration
  base_config_path = "${local.root_dir}/config/app_config.yaml"
  base_config = yamldecode(file(local.base_config_path))
  
  # Get environment from the path
  environment = basename(dirname(get_terragrunt_dir()))
  
  # Load environment-specific configuration if it exists
  env_config_path = "${local.root_dir}/config/app_config_${local.environment}.yaml"
  env_config = fileexists(local.env_config_path) ? yamldecode(file(local.env_config_path)) : {}
  
  # Merge configurations (environment overrides base)
  merged_config = merge(local.base_config, local.env_config)
  
  # Replace template variables
  final_config = {
    for key, value in local.merged_config :
    key => (
      can(regex("\\{\\{.*\\}\\}", jsonencode(value))) ?
      jsondecode(replace(jsonencode(value), "{{ environment }}", local.environment)) :
      value
    )
  }
  
  # Extract configuration values
  app_name                    = local.final_config.app.name
  aws_region                  = local.final_config.aws.region
  remote_state_bucket         = local.final_config.remote_state.bucket
  remote_state_dynamodb_table = local.final_config.remote_state.dynamodb_table
  remote_state_bucket_region  = local.final_config.remote_state.bucket_region
  common_tags                 = local.final_config.tags
}

# Configure Terragrunt to automatically store tfstate files in S3
remote_state {
  backend = "s3"
  config = {
    encrypt        = true
    bucket         = local.remote_state_bucket
    key            = "${local.app_name}/${path_relative_to_include()}/terraform.tfstate"
    region         = local.remote_state_bucket_region
    dynamodb_table = local.remote_state_dynamodb_table
  }
  
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
}

# Configure root level variables that all resources can inherit
inputs = {
  # App configuration
  app_name        = local.app_name
  app_version     = local.final_config.app.version
  app_description = local.final_config.app.description
  
  # Environment
  environment = local.environment
  
  # AWS configuration
  aws_region = local.aws_region
  
  # Additional computed values
  project_name = local.app_name
  
  # Resource naming
  resource_prefix = "${local.app_name}-${local.environment}"
  
  # Domain configuration
  domain_config = local.final_config.domain
  
  # Cognito configuration
  cognito_config = local.final_config.cognito
  
  # API Gateway configuration
  api_gateway_config = local.final_config.api_gateway
  
  # Lambda configuration
  lambda_config = local.final_config.lambda
  
  # S3 configuration
  s3_config = local.final_config.s3
  
  # DynamoDB configuration
  dynamodb_config = local.final_config.dynamodb
  
  # KMS configuration
  kms_config = local.final_config.kms
  
  # SSM configuration
  ssm_config = local.final_config.ssm
  
  # Kinesis Video configuration
  kinesis_video_config = local.final_config.kinesis_video
  
  # Monitoring configuration
  monitoring_config = local.final_config.monitoring
  
  # Security configuration
  security_config = local.final_config.security
  
  # Common tags applied to all resources
  default_tags = merge(
    local.common_tags,
    {
      Project     = local.app_name
      Environment = local.environment
      ManagedBy   = "terragrunt"
    }
  )
  
  # Full configuration for modules that need it
  full_config = local.final_config
}

# Generate provider configuration
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "aws" {
  region = "${local.aws_region}"
  
  default_tags {
    tags = {
      Project     = "${local.app_name}"
      Environment = "${local.environment}"
      ManagedBy   = "terragrunt"
    }
  }
}
EOF
}

# Configure terraform version constraints
terraform {
  # Force Terraform to keep trying to acquire a lock for up to 20 minutes if someone else already has the lock
  extra_arguments "retry_lock" {
    commands = [
      "init",
      "apply",
      "refresh",
      "import",
      "plan",
      "destroy"
    ]

    arguments = [
      "-lock-timeout=20m"
    ]
  }
  
  # Automatically format terraform files
  extra_arguments "fmt" {
    commands = ["fmt"]
    arguments = ["-recursive"]
  }
} 