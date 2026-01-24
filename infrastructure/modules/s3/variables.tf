variable "bucket_name" {
  description = "The name of the S3 bucket."
  type        = string
}

variable "versioning_enabled" {
  description = "Whether to enable versioning for the bucket."
  type        = bool
  default     = true
}

variable "sse_kms_enabled" {
  description = "Whether to enable server-side encryption with KMS."
  type        = bool
  default     = true
}

variable "bucket_key_enabled" {
  description = "Whether to enable bucket key for the bucket."
  type        = bool
  default     = true
}

variable "kms_key_arn" {
  description = "The ARN of the KMS key to use for SSE. If not set, use the default S3 KMS key."
  type        = string
  default     = null
}

variable "lifecycle_rules" {
  description = "A list of lifecycle rules for the bucket."
  type = list(object({
    id      = string
    enabled = bool
    prefix  = optional(string)
    tags    = optional(map(string))
    transitions = optional(list(object({
      days          = number
      storage_class = string
    })), [])
    expiration = optional(object({
      days = number
    }))
  }))
  default = []
}

variable "tags" {
  description = "A map of tags to assign to the bucket."
  type        = map(string)
  default     = {}
}

variable "lambda_role_arns" {
  description = "List of Lambda role ARNs allowed S3 access."
  type        = list(string)
  default     = []
  validation {
    condition     = length(var.lambda_role_arns) > 0
    error_message = "lambda_role_arns must not be empty. Pass at least one Lambda role ARN."
  }
}

variable "allowed_origins" {
  description = "List of allowed origins for S3 CORS."
  type        = list(string)
  default     = ["http://localhost:5173"]
}
