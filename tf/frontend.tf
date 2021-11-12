module "web_frontend" {
  source = "./modules/static_site"
  providers = {
    aws.ue1 = aws.ue1
  }

  bucket_name = var.web_frontend_bucket_name
  domain_name = var.web_frontend_domain
}

module "developer_dashboard" {
  source = "./modules/static_site"
  providers = {
    aws.ue1 = aws.ue1
  }

  bucket_name = var.dev_frontend_bucket_name
  domain_name = var.dev_frontend_domain
}
