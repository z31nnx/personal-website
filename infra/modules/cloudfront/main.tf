data "aws_route53_zone" "domain" {
  name = local.domain
}

resource "aws_cloudfront_origin_access_control" "default" {
  name                              = "${var.prefix}-oac"
  origin_access_control_origin_type = var.origin_access_control_origin_type
  signing_behavior                  = var.signing_behavior
  signing_protocol                  = var.signing_protocol
}

resource "aws_cloudfront_distribution" "distribution" {
  origin {
    domain_name              = var.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.default.id
    origin_id                = var.origin
  }

  enabled             = var.enabled
  web_acl_id          = var.web_acl_id
  is_ipv6_enabled     = var.is_ipv6_enabled
  comment             = var.comment
  default_root_object = var.default_root_object
  aliases             = var.aliases
  price_class         = var.price_class

  default_cache_behavior {
    allowed_methods  = var.default_cache_behavior.allowed_methods
    cached_methods   = var.default_cache_behavior.cached_methods
    target_origin_id = var.default_cache_behavior.target_origin_id

    forwarded_values {
      query_string = var.default_cache_behavior.query_string
      cookies {
        forward = var.default_cache_behavior.forward
      }
    }

    viewer_protocol_policy = var.default_cache_behavior.viewer_protocol_policy
    min_ttl                = var.default_cache_behavior.min_ttl
    default_ttl            = var.default_cache_behavior.default_ttl
    max_ttl                = var.default_cache_behavior.max_ttl
    compress               = try(var.default_cache_behavior.compress, null)
  }

  restrictions {
    geo_restriction {
      restriction_type = var.restriction_type
      locations        = var.locations
    }
  }

  dynamic "custom_error_response" {
    for_each = var.custom_error_responses
    iterator = error
    content {
      error_code            = error.value.error_code
      response_code         = error.value.response_code
      response_page_path    = error.value.response_page_path
      error_caching_min_ttl = try(error.value.error_caching_min_ttl, null)
    }
  }

  viewer_certificate {
    acm_certificate_arn      = var.certificate_arn
    ssl_support_method       = var.ssl_support_method
    minimum_protocol_version = "TLSv1.2_2021"
  }
  tags = {
    Name = "${var.prefix}-${var.distribution_name}-distribution"
  }
}

resource "aws_route53_record" "cloudfront_a" {
  for_each = toset(var.aliases)

  zone_id = data.aws_route53_zone.domain.zone_id
  name    = each.value
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.distribution.domain_name
    zone_id                = aws_cloudfront_distribution.distribution.hosted_zone_id
    evaluate_target_health = var.evaluate_target_health
  }
}

resource "aws_route53_record" "cloudfront_aaaa" {
  for_each = toset(var.aliases)

  zone_id = data.aws_route53_zone.domain.zone_id
  name    = each.value
  type    = "AAAA"

  alias {
    name                   = aws_cloudfront_distribution.distribution.domain_name
    zone_id                = aws_cloudfront_distribution.distribution.hosted_zone_id
    evaluate_target_health = var.evaluate_target_health
  }
}

