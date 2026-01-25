# BagaCam Architecture

## Overview

BagaCam is a serverless video streaming application for live and time-travel playback from a Raspberry Pi camera. Built with React and AWS services.

## System Architecture

```mermaid
flowchart TD
    subgraph Client
        Browser[Web Browser]
    end

    subgraph AWS["AWS Cloud"]
        subgraph Frontend
            CF[CloudFront CDN]
            S3[S3 Bucket]
        end

        subgraph Auth
            Cognito[Cognito User Pool]
            Google[Google OAuth]
        end

        subgraph API
            APIGW[API Gateway HTTP]
            Lambda[Lambda Functions]
        end

        subgraph Video
            KVS[Kinesis Video Streams]
        end
    end

    subgraph Device
        Pi[Raspberry Pi Camera]
    end

    Browser --> CF
    CF --> S3
    Browser --> Cognito
    Google --> Cognito
    Browser --> APIGW
    APIGW --> Lambda
    Lambda --> KVS
    Pi --> KVS

    classDef client fill:#dbeafe,stroke:#1e40af,color:#1e3a8a
    classDef aws fill:#fef3c7,stroke:#b45309,color:#78350f
    classDef device fill:#d1fae5,stroke:#047857,color:#064e3b

    class Browser client
    class CF,S3,Cognito,Google,APIGW,Lambda,KVS aws
    class Pi device
```

## User Flow

```mermaid
sequenceDiagram
    participant User
    participant App as React App
    participant Cognito
    participant API as API Gateway
    participant Lambda
    participant KVS

    User->>App: Open application
    App->>Cognito: Check authentication
    alt Not authenticated
        Cognito->>User: Redirect to Google OAuth
        User->>Cognito: Complete sign-in
        Cognito->>App: Return JWT tokens
    end
    App->>API: Request stream URL (with JWT)
    API->>Lambda: Validate and process
    Lambda->>KVS: Get HLS session URL
    KVS-->>Lambda: Return streaming URL
    Lambda-->>API: Return URL
    API-->>App: HLS streaming URL
    App->>User: Play video stream
```

## Data Flow

```mermaid
flowchart LR
    subgraph Input
        Camera[Pi Camera]
    end

    subgraph Ingest
        KVS[(Kinesis Video Streams)]
    end

    subgraph Process
        Lambda[Lambda]
    end

    subgraph Deliver
        HLS[HLS Player]
    end

    Camera -->|RTSP| KVS
    KVS -->|GetHLSStreamingSessionURL| Lambda
    Lambda -->|HLS URL| HLS

    classDef input fill:#d1fae5,stroke:#047857
    classDef process fill:#fef3c7,stroke:#b45309
    classDef deliver fill:#dbeafe,stroke:#1e40af

    class Camera input
    class KVS,Lambda process
    class HLS deliver
```

## Technology Stack

| Layer | Technology |
|-------|------------|
| Frontend | React 19, Vite, TypeScript, Tailwind CSS |
| Video Player | hls.js |
| Authentication | AWS Cognito, Google OAuth |
| API | AWS API Gateway (HTTP), Lambda (Python) |
| Video Streaming | AWS Kinesis Video Streams |
| Hosting | AWS S3, CloudFront |
| Infrastructure | Terraform, Terragrunt, SOPS |

## Infrastructure Components

### Frontend
- **S3**: Static asset hosting for React app build artifacts
- **CloudFront**: CDN distribution with HTTPS via ACM certificate

### Authentication
- **Cognito**: User pool with Google OAuth SSO
- **JWT Tokens**: Access (60 min), Refresh (30 days)

### Backend API
- **API Gateway (HTTP API)**: RESTful endpoints with JWT authorization
- **Lambda Functions**: Python 3.11 handlers

### Video Streaming
- **Kinesis Video Streams**: 24-hour retention
- **Protocols**: HLS for browser playback
- **Features**: Live and time-travel playback

### Infrastructure as Code
- **Terraform**: Infrastructure modules in `/infrastructure/modules/`
- **Terragrunt**: Environment configurations
- **SOPS**: Secret encryption with AWS KMS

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
