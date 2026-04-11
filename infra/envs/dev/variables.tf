variable "region" {
  type = string
}
variable "environment" {
  type = string
}
variable "project" {
  type = string
}
variable "owner" {
  type = string
}
variable "managedby" {
  type = string
}

variable "dns" {
  type = string
}
variable "waf_name" {
  type = string
}

variable "description" {
  type    = string
  default = null
}

variable "scope" {
  type    = string
  default = "CLOUDFRONT"
}

variable "cloudwatch_metrics_enabled" {
  type    = bool
  default = true
}

variable "sampled_requests_enabled" {
  type    = bool
  default = true
}

variable "metric_name" {
  type = string
}

variable "rules" {
  type = list(object({
    name     = string
    priority = number

    managed_rule_group_statement = object({
      name        = string
      vendor_name = string
    })

    visibility_config = object({
      cloudwatch_metrics_enabled = bool
      metric_name                = string
      sampled_requests_enabled   = bool
    })
  }))
}

variable "domain_name" {
  type = string
}
variable "validation_method" {
  type = string
}


variable "bucket_name" {
  type = string
}
variable "force_destroy" {
  type = bool
}
variable "versioning" {
  type    = string
  default = "Enabled"
}

variable "block_public_access" {
  type = object({
    block_public_acls       = bool
    block_public_policy     = bool
    ignore_public_acls      = bool
    restrict_public_buckets = bool
  })
  default = {
    block_public_acls       = true
    block_public_policy     = true
    ignore_public_acls      = true
    restrict_public_buckets = true
  }
}

variable "bucket_policy" {
  type = list(object({
    sid     = string
    effect  = string
    actions = list(string)
    principals = object({
      type        = string
      identifiers = list(string)
    })
    resources = optional(list(string))
    condition = optional(list(object({
      test     = string
      variable = string
      values   = list(string)
    })))
  }))
  default = []
}

variable "objects" {
  type = map(object({
    key          = string
    source       = string
    content_type = string
  }))
  default = {}
}

variable "distribution_name" {
  type = string
}
variable "origin_access_control_origin_type" {
  type = string
}
variable "signing_behavior" {
  type = string
}
variable "signing_protocol" {
  type = string
}

variable "enabled" {
  type = bool
}
variable "is_ipv6_enabled" {
  type = bool
}
variable "comment" {
  type = string
}
variable "default_root_object" {
  type = string
}
variable "aliases" {
  type = list(string)
}

variable "default_cache_behavior" {
  type = object({
    allowed_methods        = list(string)
    cached_methods         = list(string)
    target_origin_id       = string
    query_string           = bool
    forward                = string
    viewer_protocol_policy = string
    min_ttl                = number
    default_ttl            = number
    max_ttl                = number
    compress               = optional(bool)
  })
}

variable "custom_error_responses" {
  type = list(object({
    error_code            = number
    response_code         = number
    response_page_path    = string
    error_caching_min_ttl = optional(number)
  }))
}
variable "price_class" {
  type = string
}

variable "locations" {
  type = list(string)
}
variable "restriction_type" {
  type = string
}

variable "ssl_support_method" {
  type = string
}
variable "evaluate_target_health" {
  type = bool
}