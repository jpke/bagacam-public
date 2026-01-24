variable "table_name" {
  description = "The name of the DynamoDB table."
  type        = string
}

variable "billing_mode" {
  description = "Specifies the billing mode for the table (PROVISIONED or PAY_PER_REQUEST)."
  type        = string
  default     = "PAY_PER_REQUEST"

  validation {
    condition     = contains(["PROVISIONED", "PAY_PER_REQUEST"], var.billing_mode)
    error_message = "Billing mode must be either PROVISIONED or PAY_PER_REQUEST."
  }
}

variable "hash_key_name" {
  description = "The name of the hash key attribute."
  type        = string
}

variable "hash_key_type" {
  description = "The attribute type for the hash key (S for string, N for number, B for binary)."
  type        = string

  validation {
    condition     = contains(["S", "N", "B"], var.hash_key_type)
    error_message = "Hash key type must be S, N, or B."
  }
}

variable "range_key_name" {
  description = "The name of the range key attribute (optional)."
  type        = string
  default     = null
}

variable "range_key_type" {
  description = "The attribute type for the range key (S, N, or B). Required if range_key_name is set."
  type        = string
  default     = null

  validation {
    condition = (
      var.range_key_name == null ||
      contains(["S", "N", "B"], var.range_key_type != null ? var.range_key_type : "S")
    )
    error_message = "Range key type must be S, N, or B if range_key_name is specified."
  }
}

variable "point_in_time_recovery_enabled" {
  description = "Whether to enable point-in-time recovery."
  type        = bool
  default     = true
}

variable "server_side_encryption_enabled" {
  description = "Whether to enable server-side encryption (SSE)."
  type        = bool
  default     = true
}

variable "global_secondary_indexes" {
  description = "A list of global secondary indexes (GSIs) to create. Each object requires 'name', 'hash_key_name', 'hash_key_type', 'projection_type'. Optional: 'range_key_name', 'range_key_type', 'non_key_attributes' (for INCLUDE projection)."
  type = list(object({
    name               = string
    hash_key_name      = string
    hash_key_type      = string
    range_key_name     = optional(string)
    range_key_type     = optional(string)
    projection_type    = string # ALL, KEYS_ONLY, INCLUDE
    non_key_attributes = optional(list(string), [])
  }))
  default = []

  validation {
    condition = alltrue([
      for index in var.global_secondary_indexes : contains(["ALL", "KEYS_ONLY", "INCLUDE"], index.projection_type)
    ])
    error_message = "GSI projection_type must be one of: ALL, KEYS_ONLY, INCLUDE."
  }
  validation {
    condition = alltrue([
      for index in var.global_secondary_indexes : (index.range_key_name != null ? contains(["S", "N", "B"], index.range_key_type) : true)
    ])
    error_message = "GSI range_key_type must be S, N, or B if range_key_name is specified."
  }
  validation {
    condition = alltrue([
      for index in var.global_secondary_indexes : contains(["S", "N", "B"], index.hash_key_type)
    ])
    error_message = "GSI hash_key_type must be S, N, or B."
  }
}

variable "tags" {
  description = "A map of tags to assign to the resource."
  type        = map(string)
  default     = {}
}
