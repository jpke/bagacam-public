include {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  secrets  = yamldecode(sops_decrypt_file(find_in_parent_folders("secrets.auto.tfvars.sops.yaml")))

  # Get app name from root configuration
  root_config = read_terragrunt_config(find_in_parent_folders("root.hcl"))
  app_name    = local.root_config.inputs.app_name
  
  environment = local.env_vars.locals.environment
}

terraform {
  source = "${get_parent_terragrunt_dir()}/modules/s3"
}

dependency "kms" {
  config_path = "../../kms"
}

inputs = {
  bucket_name        = "${local.app_name}-${local.environment}-user-files-${get_aws_account_id()}"
  versioning_enabled = true
  sse_kms_enabled    = true
  kms_key_arn        = dependency.kms.outputs.key_arn
  lambda_role_arns = [
    "arn:aws:iam::${get_aws_account_id()}:role/${local.app_name}-${local.environment}-get-upload-url-role",
    "arn:aws:iam::${get_aws_account_id()}:role/${local.app_name}-${local.environment}-get-download-url-role"
  ]
  allowed_origins = [
    "http://localhost:5173",
    "https://${local.secrets.frontend_domain}"
  ]
  tags = {
    Environment = local.environment
    Service     = "user-files"
    ManagedBy   = "terragrunt"
    Project     = local.app_name
  }
} 