/**
 * API Gateway REST API Terraform Module Variables
 */

variable "api_name" {
  description = "The name of the API Gateway REST API"
  type        = string
}

variable "description" {
  description = "The description of the API Gateway REST API"
  type        = string
  default     = "API Gateway REST API"
}

variable "stage_name" {
  description = "The name of the API Gateway stage"
  type        = string
  default     = "dev"
}

variable "create_version_path" {
  description = "Whether to create a /v1 resource for API versioning"
  type        = bool
  default     = true
}

variable "cognito_user_pool_arns" {
  description = "List of Cognito User Pool ARNs to use for API Gateway authorizer"
  type        = list(string)
}

variable "log_retention_days" {
  description = "Specifies the number of days to retain API Gateway logs"
  type        = number
  default     = 30
}

variable "enable_detailed_logging" {
  description = "Enable detailed logging and tracing for API Gateway"
  type        = bool
  default     = false
}

variable "throttling_burst_limit" {
  description = "The API Gateway throttling burst limit"
  type        = number
  default     = 5000
}

variable "throttling_rate_limit" {
  description = "The API Gateway throttling rate limit"
  type        = number
  default     = 10000
}

variable "cors_allowed_origins" {
  description = "Comma-separated list of allowed origins for CORS"
  type        = string
  default     = "*"
}

variable "tags" {
  description = "A map of tags to assign to resources"
  type        = map(string)
  default     = {}
}

variable "routes" {
  description = "List of route objects to define additional API Gateway resources (path, method, integration, etc.)"
  type = list(object({
    path                             = string
    method                           = string
    lambda_invoke_arn                = string
    authorization                    = string # NONE, AWS_IAM, COGNITO_USER_POOLS, CUSTOM
    api_key_required                 = optional(bool, false)
    request_parameters               = optional(map(bool), {})
    request_models                   = optional(map(string), {})
    integration_type                 = optional(string, "AWS_PROXY")
    integration_method               = optional(string, "POST")
    integration_uri                  = optional(string)
    integration_passthrough_behavior = optional(string, "WHEN_NO_MATCH")
    integration_request_templates    = optional(map(string), {})
    integration_response_templates   = optional(map(string), {})
    integration_response_parameters  = optional(map(string), {})
    method_responses = optional(list(object({
      status_code         = string
      response_parameters = optional(map(bool), {})
      response_models     = optional(map(string), {})
    })), [])
  }))
  default = []
}
