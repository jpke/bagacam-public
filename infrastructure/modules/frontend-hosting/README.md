# Frontend Hosting Module

This Terraform module provides a complete Infrastructure-as-Code solution for hosting a React Single Page Application (SPA) using AWS S3, CloudFront, and CodePipeline/CodeBuild for automated CI/CD.

## Architecture

The module creates the following AWS resources:

### Static Hosting
- **S3 Bucket**: Stores the built frontend assets
- **CloudFront Distribution**: CDN for global content delivery with SPA routing support
- **Origin Access Identity (OAI)**: Secures S3 bucket access through CloudFront only

### CI/CD Pipeline
- **CodePipeline**: Orchestrates the build and deployment process
- **CodeBuild**: Builds the React application and deploys to S3
- **S3 Artifacts Bucket**: Stores pipeline artifacts
- **IAM Roles**: Proper permissions for CodePipeline and CodeBuild

### Key Features
- **SPA Support**: Proper error handling for client-side routing (404/403 → index.html)
- **Security**: S3 bucket is private, accessible only through CloudFront OAI
- **Caching**: Optimized cache behaviors for static assets vs. HTML files
- **Automated Deployment**: Automatic CloudFront cache invalidation after deployment

## Usage

```hcl
module "frontend_hosting" {
  source = "./modules/frontend-hosting"

  project_name = "my-app"
  environment  = "dev"

  github_connection_arn = "arn:aws:codestar-connections:us-east-1:123456789012:connection/abc123"
  github_repository     = "owner/repo-name"
  github_branch         = "main"

  environment_variables = {
    VITE_API_ENDPOINT = "https://api.example.com"
    VITE_APP_ENV      = "development"
  }

  tags = {
    Environment = "dev"
    Project     = "my-app"
  }
}
```

## Manual Setup Required

### 1. Create GitHub CodeStar Connection

Before deploying this module, you need to create a CodeStar connection to GitHub:

1. Go to AWS Console → Developer Tools → Settings → Connections
2. Click "Create connection"
3. Choose "GitHub" as the provider
4. Follow the authorization flow to connect your GitHub account
5. Copy the connection ARN and update the `github_connection_arn` variable

### 2. Update Terragrunt Configuration

In your `terragrunt.hcl` file, replace the placeholder connection ARN:

```hcl
github_connection_arn = "arn:aws:codestar-connections:us-east-1:YOUR_ACCOUNT_ID:connection/YOUR_CONNECTION_ID"
```

## Migration from AWS Amplify

If you're migrating from AWS Amplify Hosting:

1. **Deploy the new infrastructure** using this module
2. **Update DNS** to point to the new CloudFront distribution
3. **Test the new setup** thoroughly
4. **Remove the old Amplify app** once confirmed working

### Environment Variables

The module passes through all environment variables to the build process. Make sure your `buildspec.yml` and frontend build process can access these variables.

## Outputs

- `s3_bucket_id`: ID of the S3 bucket hosting the frontend
- `cloudfront_distribution_domain_name`: Domain name for accessing the application
- `cloudfront_distribution_id`: CloudFront distribution ID
- `codepipeline_name`: Name of the deployment pipeline

## Build Process

The module expects a `buildspec.yml` file in the `frontend/` directory of your repository. The build process:

1. Installs Node.js dependencies with `npm ci`
2. Builds the React app with `npm run build`
3. Syncs built files to S3
4. Invalidates CloudFront cache

## Security Considerations

- S3 bucket is private and only accessible through CloudFront
- IAM roles follow least-privilege principle
- All resources are encrypted at rest
- Public access is blocked on S3 buckets

## Cost Optimization

- Uses CloudFront PriceClass_100 (US, Canada, Europe)
- Optimized cache behaviors to reduce origin requests
- S3 lifecycle policies can be added for cost optimization 