resource "aws_amplify_app" "this" {
  name        = var.app_name
  repository  = var.repo_url
  oauth_token = var.github_oauth_token
  platform    = var.platform
  build_spec  = var.build_spec

  dynamic "custom_rule" {
    for_each = var.custom_rules
    content {
      source = custom_rule.value.source
      target = custom_rule.value.target
      status = custom_rule.value.status
    }
  }

  environment_variables = var.environment_variables

  tags = var.tags
}

resource "aws_amplify_branch" "main" {
  app_id      = aws_amplify_app.this.id
  branch_name = var.repo_branch
  stage       = var.stage
  framework   = var.framework

  environment_variables = var.environment_variables

  tags = var.tags
}

resource "aws_amplify_domain_association" "this" {
  count       = var.domain_name != null ? 1 : 0
  app_id      = aws_amplify_app.this.id
  domain_name = var.domain_name

  sub_domain {
    branch_name = var.repo_branch
    prefix      = var.domain_prefix
  }
}
