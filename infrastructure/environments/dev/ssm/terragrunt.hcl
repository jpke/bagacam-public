# Terragrunt configuration for SSM Parameter Store

# Include the root terragrunt.hcl configuration
include {
  path = find_in_parent_folders("root.hcl")
}

# Decrypt secrets from SOPS-encrypted file
locals {
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  # Load sensitive values directly from SOPS-encrypted file
  secrets = yamldecode(sops_decrypt_file(find_in_parent_folders("/secrets.auto.tfvars.sops.yaml")))

  # Get app name from root configuration
  root_config = read_terragrunt_config(find_in_parent_folders("root.hcl"))
  app_name = local.root_config.inputs.app_name
  environment = local.env_vars.locals.environment

  # Get the correct path to modules
  modules_path = "${get_parent_terragrunt_dir()}/modules/ssm-parameter"

  # Terraform content for the SSM parameters
  ssm_tf_content = <<-EOF
    terraform {
      required_providers {
        aws = {
          source  = "hashicorp/aws"
          version = "~> 4.0"
        }
      }
    }

    # Google OAuth Parameters
    module "google_client_id" {
      source      = "${local.modules_path}"
      name        = "/$${var.project_name}/$${var.environment}/google/client_id"
      description = "Google OAuth Client ID for the $${var.environment} environment"
      type        = "String"
      value       = var.google_client_id

      tags = {
        Environment = var.environment
        Service     = "auth"
        ManagedBy   = "Terragrunt"
        Project     = var.project_name
      }
    }

    module "google_client_secret" {
      source      = "${local.modules_path}"
      name        = "/$${var.project_name}/$${var.environment}/google/client_secret"
      description = "Google OAuth Client Secret for the $${var.environment} environment"
      type        = "SecureString"
      value       = var.google_client_secret

      tags = {
        Environment = var.environment
        Service     = "auth"
        ManagedBy   = "Terragrunt"
        Project     = var.project_name
      }
    }

    # Define variables
    variable "project_name" {
      description = "The name of the project"
      type        = string
    }

    variable "environment" {
      description = "The environment"
      type        = string
    }

    variable "google_client_id" {
      description = "Google OAuth Client ID"
      type        = string
    }

    variable "google_client_secret" {
      description = "Google OAuth Client Secret"
      type        = string
      sensitive   = true
    }

    # Define outputs
    output "google_auth_parameters" {
      description = "Names of the Google auth parameters"
      value = {
        google_client_id     = module.google_client_id.name
        google_client_secret = module.google_client_secret.name
      }
    }
  EOF
}

# Terraform configuration
terraform {
  # Create a multi-resource Terraform configuration in-place
  source = "."

  # Generate Terraform code for the parameters
  before_hook "generate_ssm_tf" {
    commands = ["init", "plan", "apply", "destroy"]
    execute  = ["sh", "-c", "cat > main.tf << 'EOT'\n${local.ssm_tf_content}\nEOT"]
  }
}

# Pass the decrypted secrets to Terraform
inputs = {
  environment          = local.environment
  project_name         = local.app_name
  google_client_id     = local.secrets.google_client_id
  google_client_secret = local.secrets.google_client_secret
}
