module "frontend_bucket" {
  source              = "../../modules/s3_bucket"
  bucket_name         = var.bucket_name
  versioning          = var.versioning
  force_destroy       = var.force_destroy
  objects             = var.objects
  block_public_access = var.block_public_access

  bucket_policy = [
    {
      sid    = "AllowCloudFrontServicePrincipalReadOnly"
      effect = "Allow"
      principals = {
        type        = "Service"
        identifiers = ["cloudfront.amazonaws.com"]
      }
      actions = [
        "s3:GetObject"
      ]
      resources = ["${module.frontend_bucket.bucket_arn}/*"]
      condition = [
        {
          test     = "StringEquals"
          variable = "aws:SourceArn"
          values   = [module.distribution.distribution_arn]
        }
      ]
    }
  ]

  prefix = local.prefix
}

module "certificate" {
  source            = "../../modules/acm"
  region            = var.region
  domain_name       = var.domain_name
  validation_method = var.validation_method
  prefix            = local.prefix
}

module "waf" {
  source                     = "../../modules/waf"
  description                = var.description
  waf_name                   = var.waf_name
  metric_name                = var.metric_name
  cloudwatch_metrics_enabled = var.cloudwatch_metrics_enabled
  sampled_requests_enabled   = var.sampled_requests_enabled
  scope                      = var.scope
  rules                      = var.rules
  prefix                     = local.prefix
}

module "distribution" {
  source                            = "../../modules/cloudfront"
  enabled                           = var.enabled
  distribution_name                 = var.distribution_name
  origin                            = module.frontend_bucket.bucket_id
  origin_access_control_origin_type = var.origin_access_control_origin_type
  signing_behavior                  = var.signing_behavior
  signing_protocol                  = var.signing_protocol
  web_acl_id                        = module.waf.web_acl_arn
  certificate_arn                   = module.certificate.certificate_arn
  bucket_regional_domain_name       = module.frontend_bucket.bucket_regional_domain_name
  domain                            = var.domain_name
  aliases                           = var.aliases
  is_ipv6_enabled                   = var.is_ipv6_enabled
  comment                           = var.comment
  default_root_object               = var.default_root_object
  default_cache_behavior            = var.default_cache_behavior
  custom_error_responses            = var.custom_error_responses
  price_class                       = var.price_class
  locations                         = var.locations
  restriction_type                  = var.restriction_type
  ssl_support_method                = var.ssl_support_method
  evaluate_target_health            = var.evaluate_target_health
  prefix                            = local.prefix

  depends_on = [module.certificate]
}