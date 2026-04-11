variable "prefix" {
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