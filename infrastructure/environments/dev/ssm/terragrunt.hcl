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

    # Payment Processing Parameters (conditional on stripe_secret_key)
    module "stripe_secret_key" {
      count       = var.stripe_secret_key != null ? 1 : 0
      source      = "${local.modules_path}"
      name        = "/$${var.project_name}/$${var.environment}/stripe/secret_key"
      description = "Stripe API secret key for the $${var.environment} environment"
      type        = "SecureString"
      value       = var.stripe_secret_key
      
      tags = {
        Environment = var.environment
        Service     = "payment"
        ManagedBy   = "Terragrunt"
        Project     = var.project_name
      }
    }

    module "stripe_public_key" {
      count       = var.stripe_secret_key != null ? 1 : 0
      source      = "${local.modules_path}"
      name        = "/$${var.project_name}/$${var.environment}/stripe/public_key"
      description = "Stripe API public key for the $${var.environment} environment"
      type        = "String"
      value       = var.stripe_public_key
      
      tags = {
        Environment = var.environment
        Service     = "payment"
        ManagedBy   = "Terragrunt"
        Project     = var.project_name
      }
    }

    module "stripe_webhook_secret" {
      count       = var.stripe_secret_key != null ? 1 : 0
      source      = "${local.modules_path}"
      name        = "/$${var.project_name}/$${var.environment}/stripe/webhook_secret"
      description = "Stripe webhook secret for the $${var.environment} environment"
      type        = "SecureString"
      value       = var.stripe_webhook_secret
      
      tags = {
        Environment = var.environment
        Service     = "payment"
        ManagedBy   = "Terragrunt"
        Project     = var.project_name
      }
    }

    module "stripe_price_id" {
      count       = var.stripe_secret_key != null ? 1 : 0
      source      = "${local.modules_path}"
      name        = "/$${var.project_name}/$${var.environment}/stripe/price_id"
      description = "Stripe Price ID for demo product in the $${var.environment} environment"
      type        = "String"
      value       = var.stripe_price_id
      
      tags = {
        Environment = var.environment
        Service     = "payment"
        ManagedBy   = "Terragrunt"
        Project     = var.project_name
      }
    }

    # Google OAuth Parameters
    module "google_client_id" {
      source      = "${local.modules_path}"
      name        = "/$${var.project_name}/$${var.environment}/google/client_id"
      description = "Google OAuth Client ID for the $${var.environment} environment"
      type        = "String"  # Client IDs are usually not secret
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

    # Facebook OAuth Parameters
    module "facebook_client_id" {
      source      = "${local.modules_path}"
      name        = "/$${var.project_name}/$${var.environment}/facebook/client_id"
      description = "Facebook OAuth Client ID for the $${var.environment} environment"
      type        = "String"  # Client IDs are usually not secret
      value       = var.facebook_client_id
      
      tags = {
        Environment = var.environment
        Service     = "auth"
        ManagedBy   = "Terragrunt"
        Project     = var.project_name
      }
    }

    module "facebook_client_secret" {
      source      = "${local.modules_path}"
      name        = "/$${var.project_name}/$${var.environment}/facebook/client_secret"
      description = "Facebook OAuth Client Secret for the $${var.environment} environment"
      type        = "SecureString"
      value       = var.facebook_client_secret
      
      tags = {
        Environment = var.environment
        Service     = "auth"
        ManagedBy   = "Terragrunt"
        Project     = var.project_name
      }
    }

    # Apple OAuth Parameters
    module "apple_client_id" {
      source      = "${local.modules_path}"
      name        = "/$${var.project_name}/$${var.environment}/apple/client_id"
      description = "Apple OAuth Client ID (Service ID) for the $${var.environment} environment"
      type        = "String"  # Client IDs are usually not secret
      value       = var.apple_client_id
      
      tags = {
        Environment = var.environment
        Service     = "auth"
        ManagedBy   = "Terragrunt"
        Project     = var.project_name
      }
    }

    module "apple_client_secret" {
      source      = "${local.modules_path}"
      name        = "/$${var.project_name}/$${var.environment}/apple/client_secret"
      description = "Apple OAuth Client Secret (Private Key) for the $${var.environment} environment"
      type        = "SecureString"
      value       = var.apple_client_secret
      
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

    variable "stripe_secret_key" {
      description = "Stripe API secret key"
      type        = string
      sensitive   = true
      default     = null
    }

    variable "stripe_public_key" {
      description = "Stripe API public key"
      type        = string
      default     = null
    }

    variable "stripe_webhook_secret" {
      description = "Stripe webhook secret"
      type        = string
      sensitive   = true
      default     = null
    }

    variable "stripe_price_id" {
      description = "Stripe Price ID for demo product"
      type        = string
      default     = null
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

    variable "facebook_client_id" {
      description = "Facebook OAuth Client ID"
      type        = string
    }

    variable "facebook_client_secret" {
      description = "Facebook OAuth Client Secret"
      type        = string
      sensitive   = true
    }

    variable "apple_client_id" {
      description = "Apple OAuth Client ID (Service ID)"
      type        = string
    }

    variable "apple_client_secret" {
      description = "Apple OAuth Client Secret (Private Key)"
      type        = string
      sensitive   = true
    }

    # Define outputs
    output "stripe_secret_key_name" {
      description = "Name of the Stripe API secret key parameter"
      value       = var.stripe_secret_key != null ? module.stripe_secret_key[0].name : null
      sensitive   = true
    }

    output "stripe_public_key_name" {
      description = "Name of the Stripe API public key parameter"
      value       = var.stripe_secret_key != null ? module.stripe_public_key[0].name : null
      sensitive   = true
    }

    output "stripe_webhook_secret_name" {
      description = "Name of the Stripe webhook secret parameter"
      value       = var.stripe_secret_key != null ? module.stripe_webhook_secret[0].name : null
      sensitive   = true
    }

    output "stripe_price_id_name" {
      description = "Name of the Stripe Price ID parameter"
      value       = var.stripe_secret_key != null ? module.stripe_price_id[0].name : null
      sensitive   = true
    }

    output "social_auth_parameters" {
      description = "Names of the social auth parameters"
      value = {
        google_client_id     = module.google_client_id.name
        google_client_secret = module.google_client_secret.name
        facebook_client_id     = module.facebook_client_id.name
        facebook_client_secret = module.facebook_client_secret.name
        apple_client_id     = module.apple_client_id.name
        apple_client_secret = module.apple_client_secret.name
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
  environment            = local.environment
  project_name           = local.app_name
  # Stripe parameters - set to null to disable for BAGA
  stripe_secret_key      = null
  stripe_public_key      = null
  stripe_webhook_secret  = null
  stripe_price_id        = null
  # Social auth parameters
  google_client_id       = local.secrets.google_client_id
  google_client_secret   = local.secrets.google_client_secret
  facebook_client_id     = local.secrets.facebook_client_id
  facebook_client_secret = local.secrets.facebook_client_secret
  apple_client_id        = local.secrets.apple_client_id
  apple_client_secret    = local.secrets.apple_client_secret
} 