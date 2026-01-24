include {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_vars    = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  environment = local.env_vars.locals.environment
  
  # Get app name from root configuration
  root_config = read_terragrunt_config(find_in_parent_folders("root.hcl"))
  app_name    = local.root_config.inputs.app_name
  
  alias       = "alias/${local.app_name}-${local.environment}-s3"
}

terraform {
  source = "${get_parent_terragrunt_dir()}/modules/kms"
}

inputs = {
  alias      = local.alias
  key_policy = <<EOF
{
  "Version": "2012-10-17",
  "Id": "key-default-1",
  "Statement": [
    {
      "Sid": "Enable IAM User Permissions",
      "Effect": "Allow",
      "Principal": {"AWS": "*"},
      "Action": "kms:*",
      "Resource": "*"
    }
  ]
}
EOF
  tags = {
    Environment = local.environment
    Service     = "user-files"
    ManagedBy   = "terragrunt"
    Project     = local.app_name
  }
} 