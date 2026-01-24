variable "name" {
  description = "The name of the SSM parameter. Must start with a forward slash (/)."
  type        = string
  
  validation {
    condition     = can(regex("^/", var.name))
    error_message = "SSM parameter names must begin with a forward slash (/)."
  }
}

variable "description" {
  description = "The description of the SSM parameter."
  type        = string
  default     = "Managed by Terraform"
}

variable "type" {
  description = "The type of the SSM parameter. Valid types are String, StringList, and SecureString."
  type        = string
  default     = "SecureString"
  
  validation {
    condition     = contains(["String", "StringList", "SecureString"], var.type)
    error_message = "Type must be one of: String, StringList, or SecureString."
  }
}

variable "value" {
  description = "The value of the SSM parameter. For sensitive values, mark this as sensitive in your Terragrunt configuration."
  type        = string
  sensitive   = true
}

variable "kms_key_id" {
  description = "The KMS key ID or ARN to use for encrypting SecureString parameters. If not specified, uses the default AWS KMS key."
  type        = string
  default     = null
}

variable "tier" {
  description = "The tier of the parameter. Valid values are Standard, Advanced, and IntelligentTiering."
  type        = string
  default     = "Standard"
  
  validation {
    condition     = contains(["Standard", "Advanced", "IntelligentTiering"], var.tier)
    error_message = "Tier must be one of: Standard, Advanced, or IntelligentTiering."
  }
}

variable "overwrite" {
  description = "Whether to overwrite an existing parameter with the same name."
  type        = bool
  default     = true
}

variable "tags" {
  description = "A map of tags to assign to the SSM parameter."
  type        = map(string)
  default     = {}
} 