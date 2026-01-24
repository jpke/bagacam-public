variable "api_id" {
  description = "The ID of the API Gateway V2 API."
  type        = string
}

variable "api_execution_arn" {
  description = "The execution ARN of the API Gateway V2 API."
  type        = string
}

variable "authorizer_id" {
  description = "The ID of the authorizer to attach to the routes (optional)."
  type        = string
  default     = null
}

variable "integrations" {
  description = "A map of integration definitions. Key is the route key (e.g., 'GET /path'). Value is an object with integration details."
  type = map(object({
    lambda_arn         = string
    function_name      = string
    integration_type   = optional(string, "AWS_PROXY")
    payload_format     = optional(string, "2.0")
    integration_method = optional(string, "POST")
    connection_type    = optional(string, "INTERNET")
    authorization_type = optional(string, "JWT") # Or NONE, AWS_IAM, CUSTOM
  }))
  default = {}
}

variable "tags" {
  description = "A map of tags to assign to the route resources."
  type        = map(string)
  default     = {}
}
