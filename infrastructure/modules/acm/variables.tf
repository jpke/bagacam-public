variable "domain_name" {
  description = "The domain name for which the certificate should be issued"
  type        = string
}

variable "subject_alternative_names" {
  description = "A list of domains that should be SANs in the issued certificate"
  type        = list(string)
  default     = []
}

variable "route53_zone_id" {
  description = "The Route53 zone ID for DNS validation. If not provided, manual validation will be required."
  type        = string
  default     = null
}

variable "tags" {
  description = "A map of tags to assign to the certificate"
  type        = map(string)
  default     = {}
}
