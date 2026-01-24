# RutabagaCam Architecture

## System Overview

RutabagaCam is a video streaming application that provides live and time-travel playback of video from a Raspberry Pi camera. The frontend is a React/Vite SPA deployed to AWS CloudFront, with authentication via Cognito. Video streams from the Pi to AWS Kinesis Video Streams (KVS), and Lambda functions provide the backend API for retrieving streaming URLs and managing user sessions.

## Infrastructure Components

### Frontend
- **S3**: Static asset hosting for React app build artifacts
- **CloudFront**: CDN distribution with HTTPS via ACM certificate
- **Vite/React**: SPA with TypeScript and Tailwind CSS
- **hls.js**: HLS video player for KVS stream playback

### Authentication
- **Cognito**: User pool with Google OAuth SSO
- **User Pool**: Manages user accounts and JWT tokens
- **Identity Provider**: Google OAuth integration

### Backend API
- **API Gateway (HTTP API)**: RESTful endpoints for frontend
- **Lambda Functions**: Python handlers for:
  - `get_kvs_streaming_session_url`: Generate KVS HLS streaming URLs
  - `health`: API health checks
  - Additional handlers: profile, file management, Stripe integration

### Video Streaming
- **Kinesis Video Streams**: Ingests video from Raspberry Pi camera
- **Stream**: `raspberry-pi-stream` (configurable via environment)
- **Protocols**: HLS for browser playback, supports time-travel queries

### Data & Configuration
- **DynamoDB**: User profiles, file metadata, purchase records
- **SSM Parameter Store**: Application configuration and secrets
- **KMS**: Encryption keys for sensitive data

### Infrastructure as Code
- **Terraform**: Infrastructure modules in `/infrastructure/modules/`
- **Terragrunt**: Environment configurations in `/infrastructure/environments/dev/`
- **SOPS**: Secret encryption for `.tfvars` files

## Local Development Setup

### Prerequisites
```bash
# Install Node.js 18+, Python 3.9+, AWS CLI
# Configure AWS credentials with KVS, Lambda, and DynamoDB permissions
```

### Frontend Development
```bash
cd app
npm install
npm run dev  # Runs on http://localhost:3000
```

### Backend Development
```bash
cd backend
pip install -r requirements.txt
pytest  # Run unit tests with moto mocking
```

### Local KVS Proxy (Optional)
```bash
cd scripts
npm install
npm run proxy  # Proxies KVS API calls for local testing
```

### Environment Variables
Create `app/.env.local`:
```env
VITE_KVS_STREAM_NAME=raspberry-pi-stream
VITE_API_ENDPOINT=https://your-api-gateway-url
VITE_COGNITO_USER_POOL_ID=your-pool-id
VITE_COGNITO_CLIENT_ID=your-client-id
```

## Deployment Process

### Infrastructure Deployment
```bash
cd infrastructure/environments/dev/<component>
terragrunt plan   # Preview changes
terragrunt apply  # Deploy infrastructure
```

Deploy in order:
1. `kms` - Encryption keys
2. `ssm` - Configuration parameters
3. `cognito` - Authentication
4. `acm` - SSL certificates
5. `lambda` - Backend functions
6. `api_gw` - API Gateway
7. `frontend-hosting` - S3 + CloudFront

### Frontend Deployment
```bash
cd app
npm run build  # Creates production build in dist/
# Upload dist/ to S3 bucket (automated via CodeBuild in prod)
# Invalidate CloudFront cache if needed
```

### Backend Deployment
```bash
# Lambda functions deployed automatically via Terraform
# Code packaged from backend/src/handlers/<function>/
terragrunt apply  # In infrastructure/environments/dev/lambda/
```

## Key URLs & Resources
- **CloudFront URL**: Distributed via Terraform outputs
- **API Endpoint**: `https://<api-id>.execute-api.<region>.amazonaws.com`
- **KVS Console**: AWS Console → Kinesis Video Streams → raspberry-pi-stream
