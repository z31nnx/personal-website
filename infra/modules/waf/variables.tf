variable "prefix" {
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