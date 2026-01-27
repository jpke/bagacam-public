/**
 * API Gateway HTTP API Terraform Module (v2)
 *
 * This module creates an AWS API Gateway HTTP API (v2) with Lambda proxy integration and dynamic route support.
 */

resource "aws_apigatewayv2_api" "http_api" {
  name          = var.api_name
  protocol_type = "HTTP"
  description   = var.description

  cors_configuration {
    allow_origins     = var.cors_allowed_origins
    allow_methods     = var.cors_allowed_methods
    allow_headers     = var.cors_allowed_headers
    expose_headers    = var.cors_expose_headers
    max_age           = var.cors_max_age
    allow_credentials = var.cors_allow_credentials
  }
  tags = var.tags
}

resource "aws_apigatewayv2_stage" "stage" {
  api_id      = aws_apigatewayv2_api.http_api.id
  name        = var.stage_name
  auto_deploy = true
  tags        = var.tags
  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_logs.arn
    format = jsonencode({
      requestId          = "$context.requestId"
      ip                 = "$context.identity.sourceIp"
      caller             = "$context.identity.caller"
      user               = "$context.identity.user"
      requestTime        = "$context.requestTime"
      httpMethod         = "$context.httpMethod"
      routeKey           = "$context.routeKey"
      status             = "$context.status"
      protocol           = "$context.protocol"
      responseLength     = "$context.responseLength"
      integrationStatus  = "$context.integrationStatus"
      integrationLatency = "$context.integrationLatency"
      responseLatency    = "$context.responseLatency"
    })
  }
}

resource "aws_cloudwatch_log_group" "api_logs" {
  name              = "/aws/vendedlogs/apigateway/${aws_apigatewayv2_api.http_api.id}/${var.stage_name}"
  retention_in_days = var.log_retention_days
  tags              = var.tags
}

# Dynamic route and integration creation
resource "aws_apigatewayv2_route" "route" {
  for_each  = { for r in var.routes : r.route_key => r }
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = each.value.route_key
  target    = "integrations/${aws_apigatewayv2_integration.route[each.key].id}"
}

resource "aws_apigatewayv2_integration" "route" {
  for_each               = { for r in var.routes : r.route_key => r }
  api_id                 = aws_apigatewayv2_api.http_api.id
  integration_type       = "AWS_PROXY"
  integration_method     = "POST"
  integration_uri        = each.value.lambda_invoke_arn
  payload_format_version = "2.0"
  timeout_milliseconds   = 29000
  connection_type        = "INTERNET"
  description            = "Lambda integration for ${each.value.route_key}"
}

resource "aws_lambda_permission" "api_invoke" {
  for_each      = { for r in var.routes : r.route_key => r }
  statement_id  = "AllowExecutionFromAPIGatewayHTTPAPI_${replace(replace(replace(each.value.route_key, " ", "_"), "/", "_"), "$", "dollar")}"
  action        = "lambda:InvokeFunction"
  function_name = each.value.lambda_function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.http_api.execution_arn}/*/*"
}

resource "aws_apigatewayv2_authorizer" "jwt" {
  name             = "${var.api_name}-jwt-authorizer"
  api_id           = aws_apigatewayv2_api.http_api.id
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]
  jwt_configuration {
    audience = var.jwt_audience
    issuer   = var.jwt_issuer
  }
}

# Custom domain configuration (if provided)
resource "aws_apigatewayv2_domain_name" "custom" {
  count       = var.custom_domain != null ? 1 : 0
  domain_name = var.custom_domain

  domain_name_configuration {
    certificate_arn = var.certificate_arn
    endpoint_type   = "REGIONAL"
    security_policy = "TLS_1_2"
  }

  tags = var.tags
}

# API mapping for custom domain
resource "aws_apigatewayv2_api_mapping" "custom" {
  count       = var.custom_domain != null ? 1 : 0
  api_id      = aws_apigatewayv2_api.http_api.id
  domain_name = aws_apigatewayv2_domain_name.custom[0].id
  stage       = aws_apigatewayv2_stage.stage.name
}

# Route53 DNS record for custom domain
resource "aws_route53_record" "custom_domain" {
  count   = var.custom_domain != null && var.route53_zone_id != null ? 1 : 0
  zone_id = var.route53_zone_id
  name    = var.custom_domain
  type    = "A"

  alias {
    name                   = aws_apigatewayv2_domain_name.custom[0].domain_name_configuration[0].target_domain_name
    zone_id                = aws_apigatewayv2_domain_name.custom[0].domain_name_configuration[0].hosted_zone_id
    evaluate_target_health = false
  }
}
