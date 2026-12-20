# =============================================================================
# STORAGE BROWSER — the file browser at the root of the data CDN
#
# A static React app (storage-browser/) served from an S3 website bucket as the
# distribution's default origin (cdn.tf). It needs no AWS credentials: public
# buckets are listed straight from their S3 REST endpoints and private ones
# through the CDN (?list-type=2 over OAC); files come through the CDN.
#
# Until 2026-12 this file also held a Cognito identity pool and an
# unauthenticated (guest) role with read access to every origin bucket, left
# from the Amplify StorageBrowser that 11cb588 replaced. Nothing used them
# (no Cognito calls in CloudTrail for 90 days), and they let anyone read the
# private buckets around the CDN, so they were removed.
# =============================================================================

# ---- S3 bucket: hosts the compiled React app --------------------------------
resource "aws_s3_bucket" "storage_browser_app" {
  bucket = "mco-data-cdn-browser-app"
  tags   = local.common_tags
}

resource "aws_s3_bucket_website_configuration" "storage_browser_app" {
  bucket = aws_s3_bucket.storage_browser_app.id
  index_document { suffix = "index.html" }
  error_document { key = "index.html" }
}

resource "aws_s3_bucket_public_access_block" "storage_browser_app" {
  bucket                  = aws_s3_bucket.storage_browser_app.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "storage_browser_app_public" {
  bucket = aws_s3_bucket.storage_browser_app.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "PublicReadGetObject"
      Effect    = "Allow"
      Principal = "*"
      Action    = "s3:GetObject"
      Resource  = "${aws_s3_bucket.storage_browser_app.arn}/*"
    }]
  })
  depends_on = [aws_s3_bucket_public_access_block.storage_browser_app]
}
