locals {
  # Combine primary key and GSI keys to define all necessary attributes.
  all_attributes = tomap(merge(
    {
      # Primary hash key
      "${var.hash_key_name}" = {
        name = var.hash_key_name
        type = var.hash_key_type
      }
    },
    # Primary range key (if defined)
    var.range_key_name != null ? {
      "${var.range_key_name}" = {
        name = var.range_key_name
        type = var.range_key_type
      }
    } : {},
    # GSI keys (hash and range, if defined)
    flatten([
      for index in var.global_secondary_indexes : [
        {
          "${index.hash_key_name}" = {
            name = index.hash_key_name
            type = index.hash_key_type
          }
        },
        index.range_key_name != null ? {
          "${index.range_key_name}" = {
            name = index.range_key_name
            type = index.range_key_type
          }
        } : {}
      ]
    ])...
  ))
}

resource "aws_dynamodb_table" "this" {
  name         = var.table_name
  billing_mode = var.billing_mode

  hash_key  = var.hash_key_name
  range_key = var.range_key_name

  dynamic "attribute" {
    for_each = local.all_attributes
    content {
      name = attribute.value.name
      type = attribute.value.type
    }
  }

  point_in_time_recovery {
    enabled = var.point_in_time_recovery_enabled
  }

  server_side_encryption {
    enabled = var.server_side_encryption_enabled
    # Using default AWS owned KMS key for DynamoDB (aws/dynamodb)
    # kms_key_arn = var.kms_key_arn # Add if custom KMS key needed
  }

  dynamic "global_secondary_index" {
    for_each = var.global_secondary_indexes
    content {
      name               = global_secondary_index.value.name
      hash_key           = global_secondary_index.value.hash_key_name
      range_key          = lookup(global_secondary_index.value, "range_key_name", null)
      projection_type    = global_secondary_index.value.projection_type
      non_key_attributes = lookup(global_secondary_index.value, "non_key_attributes", null)

      # read_capacity and write_capacity are only used for PROVISIONED billing mode
      # We default to PAY_PER_REQUEST, so these are omitted.
    }
  }

  tags = var.tags
}
