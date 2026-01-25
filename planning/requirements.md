# RutabagaCam: Authentication & Deployment Requirements

## Overview
Deploy the RutabagaCam app using the same infrastructure as common_baseline_baga (shared Cognito, CloudFront, CI/CD pipeline). Add real AWS Cognito authentication to replace the current mock auth, with an Account page showing user avatar and email.

## Key Decisions Made
1. **Terraform State**: Copy/share state from common_baseline_baga (same infrastructure)
2. **Auth Library**: AWS Amplify (same as common_baseline_baga)
3. **Account UI**: Header dropdown menu with Account link + Sign Out
4. **Google OAuth**: Already configured in SSM Parameter Store

## Infrastructure Requirements

### Terraform/Terragrunt State Sharing
- Copy the Terraform state from `/Users/joshuaearnest/Workspace/ai/common_baseline_baga/infrastructure/environments/dev/` to this repo
- The apps will share:
  - Same Cognito User Pool (baga-dev)
  - Same CloudFront distribution pattern
  - Same S3 hosting pattern
  - Same CI/CD pipeline pattern (CodePipeline + CodeBuild)
  - Same SSM parameters for secrets (Google OAuth credentials already there)

### Key Shared Resources
- Cognito User Pool: `baga-dev`
- Cognito Domain: `auth.{domain}`
- Google OAuth: Credentials in SSM at `/{app_name}/{environment}/google/client_id` and `client_secret`
- Remote State: S3 bucket `jke5-remote-state-bucket` with DynamoDB locking

## Frontend Requirements

### Authentication Integration
1. Install AWS Amplify packages:
   - `aws-amplify`
   - `@aws-amplify/ui-react`

2. Configure Amplify with Cognito:
   - User Pool ID, Client ID from environment variables
   - OAuth domain for social login
   - Callback/logout URLs

3. Components needed:
   - `AuthWrapper` - Wraps app with Amplify Authenticator
   - `OAuthCallback` - Handles OAuth redirect

4. Protected Routes:
   - Dashboard (video player) requires authentication
   - Landing page is public

### Account Page (Simple)
- Show user's Google avatar (from Cognito attributes)
- Show user's email
- Accessible from Header dropdown menu
- Minimal - just avatar and email display

### Header Updates
- Avatar dropdown with:
  - User avatar from Google (Cognito `picture` attribute)
  - "My Account" link showing account page
  - "Sign Out" button

### Environment Variables Required
```
VITE_AWS_REGION=us-east-1
VITE_COGNITO_USER_POOL_ID=<from terraform output>
VITE_COGNITO_CLIENT_ID=<from terraform output>
VITE_COGNITO_DOMAIN=https://baga-dev.auth.us-east-1.amazoncognito.com
VITE_CALLBACK_URL=http://localhost:5173/callback (dev) | https://{domain}/callback (prod)
VITE_LOGOUT_URL=http://localhost:5173/ (dev) | https://{domain}/ (prod)
```

## Deployment Requirements

### S3 + CloudFront
- Frontend builds to `dist/` folder
- Deploy to S3 bucket
- Invalidate CloudFront cache after deployment

### CI/CD Pipeline
- CodePipeline triggered on push to `main` branch (or `rutabagacam` branch)
- CodeBuild:
  1. `npm install`
  2. `npm run build`
  3. `aws s3 sync ./dist/ s3://{bucket} --delete`
  4. `aws cloudfront create-invalidation --distribution-id {id} --paths "/*"`

## Reference Files
- Authentication pattern: `/Users/joshuaearnest/Workspace/ai/common_baseline_baga/frontend/src/`
  - `main.jsx` - Amplify configuration
  - `components/AuthWrapper.jsx` - Auth wrapper pattern
  - `components/OAuthCallback.jsx` - OAuth callback handler
  - `App.jsx` - Protected routes pattern
- Infrastructure pattern: `/Users/joshuaearnest/Workspace/ai/common_baseline_baga/infrastructure/environments/dev/`
  - `cognito/terragrunt.hcl` - Cognito configuration
  - `frontend-hosting/terragrunt.hcl` - S3 + CloudFront + CodePipeline
  - `ssm/terragrunt.hcl` - SSM parameters for secrets
