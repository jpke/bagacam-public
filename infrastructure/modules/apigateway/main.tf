/**
 * API Gateway REST API Terraform Module
 * 
 * This module creates an API Gateway REST API with Cognito authorization and basic configuration.
 */

# Create the REST API
resource "aws_api_gateway_rest_api" "api" {
  name        = var.api_name
  description = var.description

  endpoint_configuration {
    types = ["REGIONAL"]
  }

  tags = var.tags
}

# Create a /v1 resource for API versioning
resource "aws_api_gateway_resource" "v1" {
  count = var.create_version_path ? 1 : 0

  rest_api_id = aws_api_gateway_rest_api.api.id
  parent_id   = aws_api_gateway_rest_api.api.root_resource_id
  path_part   = "v1"
}

# Create API Gateway deployment
resource "aws_api_gateway_deployment" "deployment" {
  rest_api_id = aws_api_gateway_rest_api.api.id

  # Use explicit dependencies to determine when to redeploy
  triggers = {
    # Generate a new deployment when resources change
    redeployment = sha1(jsonencode({
      rest_api          = aws_api_gateway_rest_api.api.body
      gateway_responses = join(",", [for r in aws_api_gateway_gateway_response.responses : r.response_type])
      version_path      = var.create_version_path ? aws_api_gateway_resource.v1[0].id : "none"
      authorizer        = aws_api_gateway_authorizer.cognito.id
      # Add other resources that should trigger redeployment when changed
    }))
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Create API Gateway stage
resource "aws_api_gateway_stage" "stage" {
  deployment_id = aws_api_gateway_deployment.deployment.id
  rest_api_id   = aws_api_gateway_rest_api.api.id
  stage_name    = var.stage_name

  # Enable CloudWatch logs
  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_logs.arn
    format = jsonencode({
      requestId          = "$context.requestId"
      ip                 = "$context.identity.sourceIp"
      caller             = "$context.identity.caller"
      user               = "$context.identity.user"
      requestTime        = "$context.requestTime"
      httpMethod         = "$context.httpMethod"
      resourcePath       = "$context.resourcePath"
      status             = "$context.status"
      protocol           = "$context.protocol"
      responseLength     = "$context.responseLength"
      integrationStatus  = "$context.integrationStatus"
      integrationLatency = "$context.integrationLatency"
      responseLatency    = "$context.responseLatency"
    })
  }

  tags = var.tags
}

# Create CloudWatch log group for API Gateway
resource "aws_cloudwatch_log_group" "api_logs" {
  name              = "API-Gateway-Execution-Logs_${aws_api_gateway_rest_api.api.id}/${var.stage_name}"
  retention_in_days = var.log_retention_days

  tags = var.tags
}

# Configure default method settings for the API
resource "aws_api_gateway_method_settings" "settings" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  stage_name  = aws_api_gateway_stage.stage.stage_name
  method_path = "*/*"

  settings {
    metrics_enabled        = true
    logging_level          = "INFO"
    data_trace_enabled     = var.enable_detailed_logging
    throttling_burst_limit = var.throttling_burst_limit
    throttling_rate_limit  = var.throttling_rate_limit
  }
}

# Create Cognito User Pool authorizer
resource "aws_api_gateway_authorizer" "cognito" {
  name            = "${var.api_name}-cognito-authorizer"
  rest_api_id     = aws_api_gateway_rest_api.api.id
  type            = "COGNITO_USER_POOLS"
  provider_arns   = var.cognito_user_pool_arns
  identity_source = "method.request.header.Authorization"
}

# Define custom gateway response for 4XX errors
resource "aws_api_gateway_gateway_response" "responses" {
  for_each = {
    "DEFAULT_4XX" = {
      status_code = "400"
      response_templates = {
        "application/json" = jsonencode({
          message    = "Bad request"
          requestId  = "$context.requestId"
          statusCode = 400
        })
      }
    }
    "DEFAULT_5XX" = {
      status_code = "500"
      response_templates = {
        "application/json" = jsonencode({
          message    = "Internal server error"
          requestId  = "$context.requestId"
          statusCode = 500
        })
      }
    }
    "UNAUTHORIZED" = {
      status_code = "401"
      response_templates = {
        "application/json" = jsonencode({
          message    = "Unauthorized"
          requestId  = "$context.requestId"
          statusCode = 401
        })
      }
    }
    "ACCESS_DENIED" = {
      status_code = "403"
      response_templates = {
        "application/json" = jsonencode({
          message    = "Access denied"
          requestId  = "$context.requestId"
          statusCode = 403
        })
      }
    }
    "INVALID_API_KEY" = {
      status_code = "403"
      response_templates = {
        "application/json" = jsonencode({
          message    = "Invalid API key"
          requestId  = "$context.requestId"
          statusCode = 403
        })
      }
    }
    "QUOTA_EXCEEDED" = {
      status_code = "429"
      response_templates = {
        "application/json" = jsonencode({
          message    = "Quota exceeded"
          requestId  = "$context.requestId"
          statusCode = 429
        })
      }
    }
    "THROTTLED" = {
      status_code = "429"
      response_templates = {
        "application/json" = jsonencode({
          message    = "Throttled"
          requestId  = "$context.requestId"
          statusCode = 429
        })
      }
    }
  }

  rest_api_id   = aws_api_gateway_rest_api.api.id
  response_type = each.key
  status_code   = each.value.status_code

  response_templates = each.value.response_templates

  response_parameters = {
    "gatewayresponse.header.Access-Control-Allow-Origin"  = "'${var.cors_allowed_origins}'"
    "gatewayresponse.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
    "gatewayresponse.header.Access-Control-Allow-Methods" = "'GET,POST,PUT,DELETE,OPTIONS'"
  }
}

# Dynamic API Gateway resources for user-defined routes
resource "aws_api_gateway_resource" "route" {
  for_each    = { for r in var.routes : r.path => r if r.path != "/" }
  rest_api_id = aws_api_gateway_rest_api.api.id
  parent_id   = aws_api_gateway_rest_api.api.root_resource_id
  path_part   = trim(each.value.path, "/")
}

resource "aws_api_gateway_method" "route_method" {
  for_each           = { for r in var.routes : "${r.path}:${r.method}" => r }
  rest_api_id        = aws_api_gateway_rest_api.api.id
  resource_id        = each.value.path == "/" ? aws_api_gateway_rest_api.api.root_resource_id : aws_api_gateway_resource.route[each.value.path].id
  http_method        = upper(each.value.method)
  authorization      = each.value.authorization
  api_key_required   = try(each.value.api_key_required, false)
  request_parameters = try(each.value.request_parameters, {})
  request_models     = try(each.value.request_models, {})
}

resource "aws_api_gateway_integration" "route_integration" {
  for_each                = { for r in var.routes : "${r.path}:${r.method}" => r }
  rest_api_id             = aws_api_gateway_rest_api.api.id
  resource_id             = each.value.path == "/" ? aws_api_gateway_rest_api.api.root_resource_id : aws_api_gateway_resource.route[each.value.path].id
  http_method             = upper(each.value.method)
  integration_http_method = try(each.value.integration_method, "POST")
  type                    = try(each.value.integration_type, "AWS_PROXY")
  uri                     = try(each.value.integration_uri, each.value.lambda_invoke_arn)
  passthrough_behavior    = try(each.value.integration_passthrough_behavior, "WHEN_NO_MATCH")
  request_templates       = try(each.value.integration_request_templates, {})
}

locals {
  route_method_responses = flatten([
    for r in var.routes : [
      for mr in try(r.method_responses, []) : {
        key                 = "${r.path}:${r.method}:${mr.status_code}"
        route               = r
        status_code         = mr.status_code
        response_parameters = try(mr.response_parameters, {})
        response_models     = try(mr.response_models, {})
      }
    ]
  ])
}

resource "aws_api_gateway_method_response" "route_method_response" {
  for_each            = { for mr in local.route_method_responses : mr.key => mr }
  rest_api_id         = aws_api_gateway_rest_api.api.id
  resource_id         = each.value.route.path == "/" ? aws_api_gateway_rest_api.api.root_resource_id : aws_api_gateway_resource.route[each.value.route.path].id
  http_method         = upper(each.value.route.method)
  status_code         = each.value.status_code
  response_parameters = each.value.response_parameters
  response_models     = each.value.response_models
}
