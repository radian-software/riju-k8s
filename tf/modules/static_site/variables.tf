variable "bucket_name" {
  type        = string
  description = "Name of S3 bucket. This does not affect the site at all but it must be globally unique across AWS."
}

variable "domain_name" {
  type        = string
  description = "Fully-qualified domain name for website to be available at."
}
