variable "stream_name" {
  description = "Name of the Kinesis Video Stream"
  type        = string
}

variable "iam_user_name" {
  description = "Name of the IAM user for the KVS producer"
  type        = string
}

variable "data_retention_hours" {
  description = "Data retention period in hours for the stream"
  type        = number
  default     = 24
}

variable "device_name" {
  description = "Name of the device producing the stream"
  type        = string
  default     = "default-device"
}

variable "media_type" {
  description = "Media type for the stream"
  type        = string
  default     = "video/h264"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

# IAM Roles Anywhere variables
variable "enable_iam_roles_anywhere" {
  description = "Enable IAM Roles Anywhere for certificate-based authentication"
  type        = bool
  default     = false
}

variable "ca_certificate_pem" {
  description = "PEM-encoded CA certificate for IAM Roles Anywhere trust anchor"
  type        = string
  default     = ""
}

variable "certificate_common_name" {
  description = "Common Name (CN) expected in the client certificate"
  type        = string
  default     = ""
}

variable "session_duration_seconds" {
  description = "Duration in seconds for temporary credentials (1 hour to 12 hours)"
  type        = number
  default     = 3600 # 1 hour

  validation {
    condition     = var.session_duration_seconds >= 900 && var.session_duration_seconds <= 43200
    error_message = "Session duration must be between 900 (15 min) and 43200 (12 hours) seconds."
  }
}
