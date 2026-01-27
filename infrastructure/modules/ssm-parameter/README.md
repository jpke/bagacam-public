# AWS SSM Parameter Module

This Terraform module creates and manages AWS Systems Manager Parameter Store parameters, specifically designed for storing sensitive configuration values like API keys, passwords, and other secrets.

## Features

- Creates a SSM parameter with configurable settings
- Supports all parameter types: String, StringList, and SecureString
- Allows KMS key specification for SecureString encryption
- Includes parameter tagging support

## Usage

```hcl
module "stripe_api_key" {
  source = "../../modules/ssm-parameter"

  name        = "/myapp/dev/stripe/api_key"
  description = "Stripe API key for the development environment"
  type        = "SecureString"
  value       = var.stripe_api_key  # This should be marked as sensitive
  
  tags = {
    Environment = "development"
    Service     = "payment-processing"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | The name of the SSM parameter. Must start with a forward slash (/). | `string` | n/a | yes |
| description | The description of the SSM parameter. | `string` | `"Managed by Terraform"` | no |
| type | The type of the SSM parameter. Valid types are String, StringList, and SecureString. | `string` | `"SecureString"` | no |
| value | The value of the SSM parameter. For sensitive values, mark this as sensitive in your configuration. | `string` | n/a | yes |
| kms_key_id | The KMS key ID or ARN to use for encrypting SecureString parameters. | `string` | `null` | no |
| tier | The tier of the parameter. Valid values are Standard, Advanced, and IntelligentTiering. | `string` | `"Standard"` | no |
| overwrite | Whether to overwrite an existing parameter with the same name. | `bool` | `true` | no |
| tags | A map of tags to assign to the SSM parameter. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| name | The name of the SSM parameter |
| arn | The ARN of the SSM parameter |
| version | The current version of the SSM parameter |

## Best Practices

1. Always store sensitive values in SecureString parameters
2. Use path-based naming convention for parameters (e.g., /app/environment/service/param)
3. Leverage KMS for additional encryption control
4. Tag parameters appropriately for better organization
5. Consider using parameter hierarchies for easier permission management 