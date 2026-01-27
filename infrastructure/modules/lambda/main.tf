/**
 * Lambda Function Terraform Module
 * 
 * This module creates an AWS Lambda function with associated IAM role and CloudWatch log group.
 */

# Optional local build of Lambda deployment package
locals {
  lambda_source_files = var.local_build_enabled && var.source_dir != null ? fileset(var.source_dir, "**") : []
  lambda_source_hash  = var.local_build_enabled && var.source_dir != null ? sha256(join("|", [for f in local.lambda_source_files : filesha256("${var.source_dir}/${f}")])) : "not-enabled"
  lambda_image_tag    = local.lambda_source_hash
  # Map Lambda architecture to Docker platform
  docker_platform     = var.architecture == "arm64" ? "linux/arm64" : "linux/amd64"
}

# Add ECR repository for Lambda image
resource "aws_ecr_repository" "lambda_repo" {
  name                 = var.function_name
  image_tag_mutability = "MUTABLE"
  tags                 = var.tags
}

# Build and push Docker image using null_resource and local-exec
resource "null_resource" "build_and_push_lambda_image" {
  count = var.local_build_enabled ? 1 : 0

  triggers = {
    source_files_hash = local.lambda_source_hash
    build_script_hash = var.build_script != null ? sha256(var.build_script) : "no-script-provided"
    architecture      = var.architecture
  }

  provisioner "local-exec" {
    command = var.build_script != null ? var.build_script : <<-EOT
      #!/bin/bash
      set -e
      SRC_DIR="${var.source_dir}"
      IMAGE_TAG="${local.lambda_image_tag}"
      IMAGE_NAME="${aws_ecr_repository.lambda_repo.repository_url}:$IMAGE_TAG"
      echo "Building Lambda Docker image for ${var.function_name} with tag $IMAGE_TAG..."
      docker build --platform ${local.docker_platform} -t $IMAGE_NAME $SRC_DIR
      aws ecr get-login-password --region $(aws configure get region) | docker login --username AWS --password-stdin ${aws_ecr_repository.lambda_repo.repository_url}
      docker push $IMAGE_NAME
      echo "Lambda Docker image pushed to $IMAGE_NAME"
    EOT
  }
}

# Create IAM role for the Lambda function
resource "aws_iam_role" "lambda_role" {
  name = "${var.function_name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })

  tags = var.tags
}

# Attach the AWS managed Lambda basic execution role
resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Create custom IAM policy for additional permissions
resource "aws_iam_policy" "lambda_custom_policy" {
  count = length(var.policy_statements) > 0 ? 1 : 0

  name        = "${var.function_name}-policy"
  description = "Custom policy for ${var.function_name} Lambda function"

  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = var.policy_statements
  })

  tags = var.tags
}

# Attach custom policy to the role if policy statements are provided
resource "aws_iam_role_policy_attachment" "lambda_custom_policy" {
  count = length(var.policy_statements) > 0 ? 1 : 0

  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_custom_policy[0].arn
}

# Update Lambda function to use image from ECR
resource "aws_lambda_function" "function" {
  function_name = var.function_name
  description   = var.description
  package_type  = "Image"
  image_uri     = "${aws_ecr_repository.lambda_repo.repository_url}:${local.lambda_image_tag}"
  role          = aws_iam_role.lambda_role.arn
  memory_size   = var.memory_size
  timeout       = var.timeout
  architectures = [var.architecture]
  tags          = var.tags

  # Environment variables
  dynamic "environment" {
    for_each = length(var.environment_variables) > 0 ? [1] : []
    content {
      variables = var.environment_variables
    }
  }

  # Tracing
  dynamic "tracing_config" {
    for_each = var.tracing_enabled ? [1] : []
    content {
      mode = "Active"
    }
  }

  # Layers are not supported for image-based Lambdas

  # Ensure the image is built and pushed before creating the function
  depends_on = [null_resource.build_and_push_lambda_image]
}

# Create CloudWatch log group for Lambda function
resource "aws_cloudwatch_log_group" "lambda_log_group" {
  name              = "/aws/lambda/${var.function_name}"
  retention_in_days = var.log_retention_days

  tags = var.tags
}
