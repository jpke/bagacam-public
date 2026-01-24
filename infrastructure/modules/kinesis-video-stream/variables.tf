variable "stream_name" {
  description = "Name of the Kinesis Video Stream"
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

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
} 
