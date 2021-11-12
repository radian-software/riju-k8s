variable "aws_region" {
  type        = string
  description = "AWS region to provision all resources in."
  default     = "{{ .aws.region }}"
}

variable "web_frontend_bucket_name" {
  type        = string
  description = "Name of S3 bucket for web frontend static assets. Must be globally unique."
  default     = "{{ .aws.s3.web_frontend_bucket_name }}"
}

variable "dev_frontend_bucket_name" {
  type        = string
  description = "Name of S3 bucket for developer dashboard static assets. Must be globally unique."
  default     = "{{ .aws.s3.dev_frontend_bucket_name }}"
}

variable "web_frontend_domain" {
  type        = string
  description = "Domain name for web frontend."
  default     = "{{ .dns.web_domain }}"
}

variable "dev_frontend_domain" {
  type        = string
  description = "Domain name for developer dashboard."
  default     = "{{ .dns.dev_domain }}"
}
