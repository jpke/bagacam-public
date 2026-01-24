variable "alias" {
  description = "The alias name for the KMS key (e.g., alias/baseline-app-s3)"
  type        = string
}

variable "key_policy" {
  description = "The IAM policy for the KMS key."
  type        = string
}

variable "tags" {
  description = "A map of tags to assign to the KMS key."
  type        = map(string)
  default     = {}
}
