# Spec: Deploy RutabagaCam to Production

## Overview

Deploy the RutabagaCam frontend app to production, replacing the old BAGA app in place. Reuse existing AWS infrastructure (same Cognito, CloudFront, S3, etc.) by keeping the app name as `baga` for Terraform state, but update the CI/CD pipeline to deploy from the new GitHub repository (`jpke/bagacam`).

## Goals

1. **Rename frontend** from "RutabagaCam" to "BagaCam"
2. **Update git remote** to point to new GitHub repo
3. **Migrate infrastructure config** from `common_baseline_baga` to this repo
4. **Update CI/CD source** to point to new GitHub repo (`jpke/bagacam`)
5. **Deploy frontend** via the existing CodePipeline
6. **Validate in production** - auth flow, video streaming

## Current State

- App works locally with Amplify auth, video player, account page
- Git remote points to wrong repo: `git@github.com-v2v:vibe2viable/bagacam.git`
- Infrastructure modules exist but no `environments/dev/` directory

## Technical Approach

### Git Remote Update
- Current: `git@github.com-v2v:vibe2viable/bagacam.git`
- New: `git@github.com:jpke/bagacam.git`

### App Name Strategy
- Keep `app_name: "baga"` in Terraform config to reuse existing AWS resources
- This means we connect to:
  - Existing Cognito User Pool: `baga-dev`
  - Existing CloudFront distribution
  - Existing S3 buckets
  - Same remote state path: `baga/environments/dev/...`

### Infrastructure Components

| Component | Source | Action |
|-----------|--------|--------|
| ACM Certificate | existing state | Reuse (already deployed) |
| Cognito | existing state | Reuse (already deployed) |
| KMS | existing state | Reuse (already deployed) |
| SSM | existing state | Reuse (already deployed) |
| Frontend Hosting | existing state | **Update** (change GitHub repo) |
| Lambda (KVS URL) | existing state | Reuse (already deployed) |

### Key Changes Required

1. **Update git remote** - change origin to `git@github.com:jpke/bagacam.git`
2. **Copy environments/dev from common_baseline_baga** - contains terragrunt.hcl files
3. **Copy SOPS secrets file** - contains encrypted GitHub connection, domain, OAuth creds
4. **Update secrets file** - change `github_repository` to `jpke/bagacam`
5. **Update app_config.yaml** - change app name from `rutabagacam` to `baga`
6. **Run terragrunt apply on frontend-hosting** - updates CodePipeline source

### CI/CD Pipeline Flow

```
GitHub (jpke/bagacam:main)
    |
    v (AWS CodeConnections)
CodePipeline
    |
    v
CodeBuild
    - npm install
    - npm run build
    - aws s3 sync dist/ s3://baga-dev-frontend
    - aws cloudfront create-invalidation
    |
    v
CloudFront (serves from S3)
```

### Components NOT Needed

- DynamoDB tables (no purchases, no user profiles needed)
- API Gateway HTTP routes (KVS Lambda is direct, no REST endpoints)
- Social whitelist Lambda (not restricting who can sign in)
- S3 file storage (no user uploads)

## Validation Steps

1. **After terragrunt apply:**
   - Check CloudFront distribution is accessible
   - Check CodePipeline triggered on GitHub push

2. **After first deployment:**
   - Navigate to production URL
   - Test Google OAuth login
   - Verify video player loads KVS stream

## Risks and Mitigations

| Risk | Mitigation |
|------|------------|
| State file mismatch | Using same app name + state bucket ensures state is found |
| CodePipeline permission to new repo | May need to authorize new repo in AWS Console |
| Cognito callback URLs | Already includes localhost:5173 and production domain |

## Success Criteria
- [ ] Git remote updated to jpke/bagacam
- [ ] Code pushed to new GitHub repo
- [ ] Terragrunt plan shows only frontend-hosting changes
- [ ] CodePipeline deploys successfully
- [ ] Production site accessible and auth works
