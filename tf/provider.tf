locals {
  tags = {
    Terraform       = "Managed by Terraform"
    BillingCategory = "Riju"
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.tags
  }
}

provider "aws" {
  alias = "ue1"

  region = "us-east-1"

  default_tags {
    tags = local.tags
  }
}
