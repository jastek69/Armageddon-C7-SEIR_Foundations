resource "aws_s3_bucket" "rds_data" {
  bucket = "taaops-oregon-s3-rds"
}

resource "aws_s3_bucket" "alb_logs" {
  bucket = "taaops-oregon-alb-logs"
  force_destroy = true # Allow Terraform to delete the bucket even if it contains objects. - Only for DEV/TEST use!
}

# CloudFront standard logs bucket (ACLs must be enabled for legacy logging).
resource "aws_s3_bucket" "cloudfront_logs" {
  bucket        = "taaops-cloudfront-logs-${data.aws_caller_identity.taaops_self01.account_id}"
  force_destroy = true # Allow Terraform to delete the bucket even if it contains objects. - Only for DEV/TEST use!
}

resource "aws_s3_bucket_public_access_block" "rds_data" {
  bucket                  = aws_s3_bucket.rds_data.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "alb_logs" {
  bucket                  = aws_s3_bucket.alb_logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "cloudfront_logs" {
  bucket                  = aws_s3_bucket.cloudfront_logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "rds_data" {
  bucket = aws_s3_bucket.rds_data.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_versioning" "alb_logs" {
  bucket = aws_s3_bucket.alb_logs.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_versioning" "cloudfront_logs" {
  bucket = aws_s3_bucket.cloudfront_logs.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "rds_data" {
  bucket = aws_s3_bucket.rds_data.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = local.taaops_kms_key_id
    }
  }
}

# Dedicated ALB logs bucket encryption.
resource "aws_s3_bucket_server_side_encryption_configuration" "alb_logs" {
  bucket = aws_s3_bucket.alb_logs.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "cloudfront_logs" {
  bucket = aws_s3_bucket.cloudfront_logs.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# CloudFront legacy standard logs require ACLs enabled (Object Ownership must not be bucket owner enforced).
resource "aws_s3_bucket_ownership_controls" "cloudfront_logs" {
  bucket = aws_s3_bucket.cloudfront_logs.id
  rule {
    object_ownership = "ObjectWriter"
  }
}

resource "aws_s3_bucket_acl" "cloudfront_logs" {
  bucket     = aws_s3_bucket.cloudfront_logs.id
  acl        = "private"
  depends_on = [aws_s3_bucket_ownership_controls.cloudfront_logs]
}

# Allow ALB to deliver access logs into this bucket/prefix.
resource "aws_s3_bucket_policy" "alb_logs" {
  bucket = aws_s3_bucket.alb_logs.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AWSLogDeliveryGetBucketAcl"
        Effect = "Allow"
        Principal = {
          Service = "logdelivery.elasticloadbalancing.amazonaws.com"
        }
        Action   = "s3:GetBucketAcl"
        Resource = aws_s3_bucket.alb_logs.arn
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.taaops_self01.account_id
          }
        }
      },
      {
        Sid    = "AWSLogDeliveryWrite"
        Effect = "Allow"
        Principal = {
          Service = "logdelivery.elasticloadbalancing.amazonaws.com"
        }
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.alb_logs.arn}/alb/taaops/AWSLogs/${data.aws_caller_identity.taaops_self01.account_id}/*"
        Condition = {
          StringEquals = {
            "s3:x-amz-acl"      = "bucket-owner-full-control"
            "aws:SourceAccount" = data.aws_caller_identity.taaops_self01.account_id
          }
        }
      }
    ]
  })
}



# Explanation: This bucket is Galactus's incident archive—postmortems go here.
resource "aws_s3_bucket" "galactus_ir_reports_bucket01" {
  bucket = "${var.project_name}-ir-reports-${data.aws_caller_identity.galactus_self01.account_id}"
  force_destroy = true # Allow Terraform to delete the bucket even if it contains objects. - Only for DEV/TEST use!
  tags = {
    Name = "${var.project_name}-ir-reports-bucket01"
  }
}

# Explanation: Galactus blocks public access—incident reports are not fan fiction for the public internet.
resource "aws_s3_bucket_public_access_block" "galactus_ir_reports_pab01" {
  bucket                  = aws_s3_bucket.galactus_ir_reports_bucket01.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
