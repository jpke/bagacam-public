# Create integrations for each route definition
resource "aws_apigatewayv2_integration" "this" {
  for_each = var.integrations

  api_id                 = var.api_id
  integration_type       = each.value.integration_type
  integration_uri        = each.value.lambda_arn
  integration_method     = each.value.integration_method
  payload_format_version = each.value.payload_format
  connection_type        = each.value.connection_type
}

# Create routes and link them to integrations and the authorizer (if provided)
resource "aws_apigatewayv2_route" "this" {
  for_each = var.integrations

  api_id             = var.api_id
  route_key          = each.key
  target             = "integrations/${aws_apigatewayv2_integration.this[each.key].id}"
  authorization_type = lookup(each.value, "authorization_type", var.authorizer_id != null ? "JWT" : "NONE")
  authorizer_id      = lookup(each.value, "authorization_type", var.authorizer_id != null ? "JWT" : "NONE") != "NONE" ? var.authorizer_id : null
}

# Add Lambda invoke permissions for API Gateway
resource "aws_lambda_permission" "api_invoke" {
  for_each = var.integrations

  statement_id  = "AllowAPIGateway-${replace(replace(replace(replace(each.key, " ", "_"), "/", "_"), "{", ""), "}", "")}"
  action        = "lambda:InvokeFunction"
  function_name = each.value.function_name
  principal     = "apigateway.amazonaws.com"

  # Use a wildcard in the source ARN to allow any stage and method params
  # Format: arn:aws:execute-api:${region}:${account_id}:${api_id}/${stage}/${method}/${path}
  source_arn = "${var.api_execution_arn}/*/*"
}
