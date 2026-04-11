variable "prefix" {
  type = string
}
variable "distribution_name" {
  type = string
}
variable "origin" {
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
variable "bucket_regional_domain_name" {
  type = string
}
variable "domain" {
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
variable "certificate_arn" {
  type = string
}
variable "web_acl_id" {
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