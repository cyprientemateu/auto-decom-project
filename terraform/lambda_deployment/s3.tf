resource "aws_s3_bucket" "scripts_bucket" {
  bucket        = var.s3_bucket_name
  force_destroy = true # <-- this allows Terraform to delete all objects and versions 
  tags = {
    Name        = "lambda-scripts"
    Environment = lookup(var.tags, "environment", "dev")
    ManagedBy   = "terraform"
  }
}

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.scripts_bucket.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_s3_bucket_public_access_block" "block" {
  bucket                  = aws_s3_bucket.scripts_bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
# Enable encryption (SSE-S3 by default)
resource "aws_s3_bucket_server_side_encryption_configuration" "sse" {
  bucket = aws_s3_bucket.scripts_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}