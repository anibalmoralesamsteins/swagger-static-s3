# Swagger UI Static Site on AWS

This Terraform project creates the AWS infrastructure to host your Swagger UI documentation as a static website using S3 and CloudFront.

## Architecture

- **S3 Bucket**: Hosts the static Swagger UI files and your swagger.json
- **CloudFront**: CDN for global distribution and HTTPS termination
- **Origin Access Control**: Secure access from CloudFront to S3

## Prerequisites

1. AWS CLI configured with appropriate credentials
2. Terraform >= 1.0 installed
3. Your swagger.json file in the project root

## Deployment

1. Clone this repository and ensure your swagger.json is in the root directory

2. Copy the example variables file:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

3. Edit `terraform.tfvars` with your desired values:
   - `bucket_name`: Must be globally unique
   - `aws_region`: Your preferred AWS region
   - `tags`: Resource tags for organization

4. Initialize and deploy:
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

5. Access your Swagger UI at the CloudFront URL provided in the output.

## Configuration

### Variables

- `aws_region`: AWS region for deployment (default: us-east-1)
- `bucket_name`: S3 bucket name (must be globally unique)
- `cloudfront_price_class`: CloudFront price class for cost optimization
- `tags`: Resource tags

### Outputs

After deployment, you'll get:
- S3 bucket name and website endpoint
- CloudFront distribution ID and domain name
- Direct Swagger UI URL

## Security

- S3 bucket is configured with Origin Access Control (OAC)
- CloudFront enforces HTTPS redirection
- Public access is controlled through CloudFront only

## Cost Optimization

- Uses CloudFront PriceClass_100 by default (US, Canada, Europe)
- S3 Standard storage class
- CloudFront caching enabled with reasonable TTL values

## Cleanup

To destroy the infrastructure:
```bash
terraform destroy
```

Note: Ensure the S3 bucket is empty before destroying, or set `force_destroy = true` on the bucket resource.

## Project Structure

```
├── main.tf                    # Main Terraform configuration
├── variables.tf               # Variable definitions
├── outputs.tf                 # Output definitions
├── terraform.tfvars.example   # Example variable values
├── swagger.json               # Your API specification
├── templates/
│   └── index.html.tpl         # Swagger UI HTML template
└── README.md                  # This file
```