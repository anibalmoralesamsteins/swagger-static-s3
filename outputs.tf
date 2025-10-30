output "s3_bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.swagger_ui_bucket.id
}

output "s3_website_endpoint" {
  description = "S3 website endpoint"
  value       = aws_s3_bucket_website_configuration.swagger_ui_website.website_endpoint
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID"
  value       = aws_cloudfront_distribution.swagger_ui_distribution.id
}

output "cloudfront_domain_name" {
  description = "CloudFront distribution domain name"
  value       = aws_cloudfront_distribution.swagger_ui_distribution.domain_name
}

output "swagger_ui_url" {
  description = "URL to access the Swagger UI"
  value       = "https://${aws_cloudfront_distribution.swagger_ui_distribution.domain_name}"
}