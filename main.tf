# Configure the AWS Provider
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# S3 bucket for static website hosting
resource "aws_s3_bucket" "swagger_ui_bucket" {
  bucket = var.bucket_name
}

# Configure public access block (allow public access for static website)
resource "aws_s3_bucket_public_access_block" "swagger_ui_bucket_pab" {
  bucket = aws_s3_bucket.swagger_ui_bucket.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# S3 bucket website configuration
resource "aws_s3_bucket_website_configuration" "swagger_ui_website" {
  bucket = aws_s3_bucket.swagger_ui_bucket.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }
}

# S3 bucket policy to allow public read access
resource "aws_s3_bucket_policy" "swagger_ui_bucket_policy" {
  bucket = aws_s3_bucket.swagger_ui_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.swagger_ui_bucket.arn}/*"
      },
    ]
  })

  depends_on = [aws_s3_bucket_public_access_block.swagger_ui_bucket_pab]
}

# Upload Swagger JSON file
resource "aws_s3_object" "swagger_json" {
  bucket       = aws_s3_bucket.swagger_ui_bucket.id
  key          = "swagger.json"
  source       = "swagger.json"
  etag         = filemd5("swagger.json")
  content_type = "application/json"
}

# Upload Swagger UI HTML file
resource "aws_s3_object" "swagger_ui_html" {
  bucket       = aws_s3_bucket.swagger_ui_bucket.id
  key          = "index.html"
  content      = local.swagger_ui_html
  content_type = "text/html"
  etag         = md5(local.swagger_ui_html)
}

# Local values for Swagger UI HTML
locals {
  swagger_ui_html = templatefile("${path.module}/templates/index.html.tpl", {
    swagger_json_url = "swagger.json"
    api_title        = "Actualizar Producto API"
  })
}

# CloudFront Origin Access Control
resource "aws_cloudfront_origin_access_control" "swagger_ui_oac" {
  name                              = "swagger-ui-oac"
  description                       = "OAC for Swagger UI S3 bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# CloudFront distribution
resource "aws_cloudfront_distribution" "swagger_ui_distribution" {
  origin {
    domain_name              = aws_s3_bucket.swagger_ui_bucket.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.swagger_ui_oac.id
    origin_id                = "S3-${aws_s3_bucket.swagger_ui_bucket.id}"
  }

  enabled             = true
  is_ipv6_enabled     = true
  comment             = "Swagger UI CloudFront Distribution"
  default_root_object = "index.html"

  default_cache_behavior {
    allowed_methods  = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3-${aws_s3_bucket.swagger_ui_bucket.id}"

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "redirect-to-https"
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
  }

  price_class = var.cloudfront_price_class

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = var.tags
}

# Update S3 bucket policy to allow CloudFront access
resource "aws_s3_bucket_policy" "swagger_ui_bucket_policy_cloudfront" {
  bucket = aws_s3_bucket.swagger_ui_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowCloudFrontServicePrincipal"
        Effect    = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.swagger_ui_bucket.arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.swagger_ui_distribution.arn
          }
        }
      }
    ]
  })

  depends_on = [aws_s3_bucket_public_access_block.swagger_ui_bucket_pab]
}