/**
 * # AWS SSM Parameter Module
 *
 * This module creates an AWS SSM Parameter Store parameter for storing sensitive configuration values.
 */

resource "aws_ssm_parameter" "this" {
  name        = var.name
  description = var.description
  type        = var.type
  value       = var.value
  key_id      = var.kms_key_id
  tier        = var.tier
  
  tags = merge(
    var.tags,
    {
      ManagedBy = "Terraform"
    }
  )
  
  # lifecycle {
  #   ignore_changes = [
  #     value
  #   ]
  # }
} 