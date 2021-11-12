terraform {
  backend "s3" {
    region = "{{ .aws.region }}"
    bucket = "{{ .aws.s3.terraform_bucket_name }}"
    key    = "state"
  }
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 3.65"
    }
  }
}
