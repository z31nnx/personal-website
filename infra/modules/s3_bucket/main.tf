resource "aws_s3_bucket" "bucket" {
  bucket        = "${var.prefix}-${var.bucket_name}"
  force_destroy = var.force_destroy

  tags = {
    Name = "${var.prefix}-${var.bucket_name}"
  }
}

resource "aws_s3_bucket_public_access_block" "block_public_access" {
  bucket = aws_s3_bucket.bucket.id

  block_public_acls       = var.block_public_access.block_public_acls
  block_public_policy     = var.block_public_access.block_public_policy
  ignore_public_acls      = var.block_public_access.ignore_public_acls
  restrict_public_buckets = var.block_public_access.restrict_public_buckets
}

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.bucket.id
  versioning_configuration {
    status = var.versioning
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "encryption" {
  bucket = aws_s3_bucket.bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

data "aws_iam_policy_document" "policy" {
  dynamic "statement" {
    for_each = var.bucket_policy
    iterator = stmt

    content {
      sid     = stmt.value.sid
      effect  = stmt.value.effect
      actions = stmt.value.actions
      resources = coalesce(
        stmt.value.resources,
        [
          aws_s3_bucket.bucket.arn,
          "${aws_s3_bucket.bucket.arn}/*"
        ]
      )

      principals {
        type        = stmt.value.principals.type
        identifiers = stmt.value.principals.identifiers
      }

      dynamic "condition" {
        for_each = coalesce(stmt.value.condition, [])
        content {
          test     = condition.value.test
          variable = condition.value.variable
          values   = condition.value.values
        }
      }
    }
  }
}

resource "aws_s3_bucket_policy" "bucket_policy" {
  count  = length(var.bucket_policy) > 0 ? 1 : 0
  bucket = aws_s3_bucket.bucket.id
  policy = data.aws_iam_policy_document.policy.json

  depends_on = [aws_s3_bucket_public_access_block.block_public_access]
}

resource "aws_s3_object" "object" {
  for_each = var.objects

  bucket       = aws_s3_bucket.bucket.id
  key          = each.value.key
  content_type = each.value.content_type
  source       = each.value.source
}