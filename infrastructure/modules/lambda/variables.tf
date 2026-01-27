/**
 * Lambda Function Terraform Module Variables
 */

variable "function_name" {
  description = "The name of the Lambda function"
  type        = string
}

variable "description" {
  description = "Description of the Lambda function"
  type        = string
  default     = ""
}

variable "handler" {
  description = "The function entrypoint in your code"
  type        = string
}

variable "runtime" {
  description = "The runtime environment for the Lambda function"
  type        = string
  default     = "python3.10"
}

variable "memory_size" {
  description = "Amount of memory in MB the Lambda function can use at runtime"
  type        = number
  default     = 128
}

variable "timeout" {
  description = "The amount of time your Lambda function has to run in seconds"
  type        = number
  default     = 3
}

variable "filename" {
  description = "The path to the function's deployment package within the local filesystem"
  type        = string
}

variable "source_code_hash" {
  description = "Used to trigger updates when file content changes"
  type        = string
}

variable "environment_variables" {
  description = "Environment variables to pass to the Lambda function"
  type        = map(string)
  default     = {}
}

variable "layers" {
  description = "List of Lambda Layer Version ARNs to attach to your Lambda Function"
  type        = list(string)
  default     = []
}

variable "tracing_enabled" {
  description = "Whether to enable X-Ray tracing"
  type        = bool
  default     = false
}

variable "architecture" {
  description = "Lambda function architecture"
  type        = string
  default     = "arm64"
  validation {
    condition     = contains(["x86_64", "arm64"], var.architecture)
    error_message = "Architecture must be one of: x86_64, arm64"
  }
}

variable "log_retention_days" {
  description = "Specifies the number of days you want to retain log events in the Lambda function log group"
  type        = number
  default     = 14
}

variable "policy_statements" {
  description = "Additional IAM policy statements to attach to the Lambda function role"
  type = list(object({
    Effect    = string
    Action    = list(string)
    Resource  = list(string)
    Condition = optional(map(map(string)))
  }))
  default = []
}

variable "tags" {
  description = "A map of tags to assign to resources"
  type        = map(string)
  default     = {}
}

# Variables for local Lambda package building
variable "local_build_enabled" {
  description = "Whether to enable local building of the Lambda deployment package. If enabled, the Docker image will be tagged with a sha256 hash of the source files."
  type        = bool
  default     = false
}

variable "source_dir" {
  description = "The directory containing the Lambda source code. Used for local build and image tagging (sha256 of source)."
  type        = string
  default     = null
}

variable "build_script" {
  description = "Custom build script to use instead of the default one"
  type        = string
  default     = null
}
