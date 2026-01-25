# Terragrunt configuration for Kinesis Video Stream

include {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  # Load sensitive values from SOPS-encrypted file
  secrets = yamldecode(sops_decrypt_file(find_in_parent_folders("secrets.auto.tfvars.sops.yaml")))

  # Get app name from root configuration
  root_config = read_terragrunt_config(find_in_parent_folders("root.hcl"))
  app_name    = local.root_config.inputs.app_name
  environment = local.env_vars.locals.environment
}

terraform {
  source = "${get_parent_terragrunt_dir()}/modules/kinesis-video-stream"
}

inputs = {
  stream_name          = local.secrets.kvs_stream_name
  iam_user_name        = local.secrets.kvs_iam_user_name
  data_retention_hours = 72 # 3 days

  # IAM Roles Anywhere configuration
  enable_iam_roles_anywhere = true
  certificate_common_name   = local.secrets.kvs_certificate_common_name
  session_duration_seconds  = 3600 # 1 hour

  # CA certificate PEM from SOPS
  ca_certificate_pem = local.secrets.kvs_ca_certificate_pem

  tags = {
    Environment = local.environment
  }

  # Match existing resource state (no device_name/media_type set)
  device_name = null
  media_type  = null
}
