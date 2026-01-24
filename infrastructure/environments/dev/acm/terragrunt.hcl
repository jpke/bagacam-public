# Terragrunt configuration for ACM certificate for Cognito custom domain

# Include the root terragrunt.hcl configuration
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  # Still need secrets for sensitive domain information
  secrets     = yamldecode(sops_decrypt_file(find_in_parent_folders("secrets.auto.tfvars.sops.yaml")))
  env_vars    = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  root_config = read_terragrunt_config(find_in_parent_folders("root.hcl"))
}

# Configure terraform module source
terraform {
  source = "${get_parent_terragrunt_dir()}/modules/acm"
}

# Pass variables to the module
inputs = {
  domain_name = local.secrets.domain
  subject_alternative_names = [
    "api.${local.secrets.domain}",
    "auth.${local.secrets.domain}"
  ]
  route53_zone_id = local.secrets.domain_hosted_zone

  # Use tags from configuration system with additional service-specific tags
  tags = {
    Environment = local.env_vars.locals.environment
    Service     = "ssl-certificate"
    ManagedBy   = "terragrunt"
    Project     = local.root_config.inputs.project_name
    Purpose     = "Multi-domain certificate for frontend API and auth"
  }
} 