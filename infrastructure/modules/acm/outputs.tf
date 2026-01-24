output "certificate_arn" {
  description = "The ARN of the certificate"
  value       = aws_acm_certificate.cert.arn
}

output "certificate_domain_name" {
  description = "The domain name for which the certificate is issued"
  value       = aws_acm_certificate.cert.domain_name
}

output "certificate_status" {
  description = "Status of the certificate"
  value       = aws_acm_certificate.cert.status
}

output "domain_validation_options" {
  description = "A list of attributes to feed into other resources to complete certificate validation"
  value       = aws_acm_certificate.cert.domain_validation_options
}
