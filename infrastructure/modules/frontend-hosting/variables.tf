variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
}

variable "tags" {
  description = "A map of tags to assign to the resources"
  type        = map(string)
  default     = {}
}

variable "github_connection_arn" {
  description = "ARN of the CodeStar connection to GitHub"
  type        = string
}

variable "github_repository" {
  description = "GitHub repository in the format owner/repo-name"
  type        = string
}

variable "github_branch" {
  description = "GitHub branch to deploy from"
  type        = string
  default     = "main"
}

variable "environment_variables" {
  description = "Environment variables to pass to the build process"
  type        = map(string)
  default     = {}
}

variable "log_retention_days" {
  description = "Number of days to retain CloudWatch logs"
  type        = number
  default     = 30
}

variable "custom_domain" {
  description = "Custom domain name for the frontend (e.g., app.example.com)"
  type        = string
  default     = null
}

variable "custom_domain_www" {
  description = "Whether to create a CNAME record for the www subdomain"
  type        = bool
  default     = true
}

variable "route53_zone_id" {
  description = "Route53 hosted zone ID for the custom domain"
  type        = string
  default     = null
}

variable "certificate_arn" {
  description = "ARN of the ACM certificate for the custom domain"
  type        = string
  default     = null
}

variable "buildspec_path" {
  description = "Relative path to the buildspec.yml file for CodeBuild. Defaults to 'frontend/buildspec.yml' for SPA, or can be set to e.g. 'landing/buildspec.yml' for static sites."
  type        = string
  default     = "buildspec.yml"
}

variable "source_directory" {
  description = "Relative path to the source directory for CodePipeline/CodeBuild. Defaults to 'frontend' for SPA, or can be set to 'landing' for static sites."
  type        = string
  default     = "frontend"
}
