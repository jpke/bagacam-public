variable "app_name" {
  description = "Name of the Amplify app"
  type        = string
}

variable "repo_url" {
  description = "Repository URL for the frontend"
  type        = string
}

variable "repo_branch" {
  description = "Branch to connect (e.g., main)"
  type        = string
  default     = "main"
}

variable "framework" {
  description = "Framework for Amplify app"
  type        = string
  default     = "Web"
}

variable "github_oauth_token" {
  description = "GitHub OAuth token for Amplify to access the repo"
  type        = string
  sensitive   = true
  default     = null
}

variable "platform" {
  description = "Platform for Amplify app"
  type        = string
  default     = "WEB"
}

variable "build_spec" {
  description = "Amplify build specification (YAML as string)"
  type        = string
  default     = <<EOT
version: 1
applications:
  - appRoot: frontend
    frontend:
      phases:
        preBuild:
          commands:
            - echo "Cleaning up npm cache and dependencies to fix Rollup native module issue"
            - rm -rf node_modules package-lock.json
            - npm cache clean --force
            - npm install
        build:
          commands:
            - npm run build
      artifacts:
        baseDirectory: dist
        files:
          - '**/*'
      cache:
        paths: []
EOT
}

variable "custom_rules" {
  description = "Custom rules for Amplify app"
  type = list(object({
    source = string
    target = string
    status = string
  }))
  default = [{
    source = "/<*>"
    target = "/index.html"
    status = "404-200"
  }]
}

variable "environment_variables" {
  description = "Environment variables for Amplify app and branch"
  type        = map(string)
  default     = {}
}

variable "stage" {
  description = "Stage for the Amplify branch (e.g., PRODUCTION)"
  type        = string
  default     = "PRODUCTION"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable "domain_name" {
  description = "Custom domain to associate (optional)"
  type        = string
  default     = null
}

variable "domain_prefix" {
  description = "Subdomain prefix for the branch (e.g., www)"
  type        = string
  default     = "www"
}
