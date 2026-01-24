variable "api_name" {
  description = "The name of the HTTP API"
  type        = string
}

variable "description" {
  description = "The description of the HTTP API"
  type        = string
  default     = ""
}

variable "stage_name" {
  description = "The name of the API Gateway stage"
  type        = string
  default     = "$default"
}

variable "log_retention_days" {
  description = "Number of days to retain API Gateway logs"
  type        = number
  default     = 30
}

variable "cors_allowed_origins" {
  description = "List of allowed origins for CORS"
  type        = list(string)
  default     = ["*"]
}

variable "cors_allowed_methods" {
  description = "List of allowed HTTP methods for CORS"
  type        = list(string)
  default     = ["GET", "POST", "OPTIONS"]
}

variable "cors_allowed_headers" {
  description = "List of allowed headers for CORS"
  type        = list(string)
  default     = ["Content-Type", "X-Amz-Date", "Authorization", "X-Api-Key", "X-Amz-Security-Token"]
}

variable "cors_expose_headers" {
  description = "List of headers to expose via CORS"
  type        = list(string)
  default     = []
}

variable "cors_max_age" {
  description = "CORS max age in seconds"
  type        = number
  default     = 86400
}

variable "cors_allow_credentials" {
  description = "Whether to allow credentials in CORS"
  type        = bool
  default     = false
}

variable "routes" {
  description = "List of route objects for HTTP API routes"
  type = list(object({
    route_key            = string # e.g. 'GET /health'
    lambda_invoke_arn    = string
    lambda_function_name = string
  }))
  default = []
}

variable "tags" {
  description = "A map of tags to assign to resources"
  type        = map(string)
  default     = {}
}

variable "jwt_audience" {
  description = "List of JWT audiences for the HTTP API authorizer."
  type        = list(string)
  default     = []
}

variable "jwt_issuer" {
  description = "JWT issuer for the HTTP API authorizer."
  type        = string
  default     = ""
}

variable "custom_domain" {
  description = "Custom domain name for the API Gateway (e.g., api.example.com). If not provided, will use default API Gateway domain."
  type        = string
  default     = null
}

variable "certificate_arn" {
  description = "ARN of the SSL certificate for the custom domain. Required when using custom_domain."
  type        = string
  default     = null
}

variable "route53_zone_id" {
  description = "The Route53 hosted zone ID for creating DNS records. Required when using custom_domain."
  type        = string
  default     = null
}
