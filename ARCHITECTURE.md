# BagaCam Architecture

## Overview

BagaCam is a serverless video streaming application that enables live and time-travel playback from a Raspberry Pi camera using AWS managed services.

## System Architecture

```mermaid
flowchart TD
    subgraph Client
        Browser[Web Browser<br/>React + hls.js]
    end

    subgraph AWS Cloud
        subgraph Edge
            CDN[CloudFront]
            S3[S3 Static Hosting]
        end

        subgraph Auth
            Cognito[Cognito<br/>Google OAuth]
        end

        subgraph API
            APIGW[API Gateway]
            Lambda[Lambda<br/>Python]
        end

        subgraph Video
            KVS[Kinesis Video Streams<br/>24h Archive]
        end
    end

    subgraph Edge Device
        RPi[Raspberry Pi<br/>Camera]
    end

    Browser -->|Static Assets| CDN
    CDN --> S3
    Browser <-->|OAuth| Cognito
    Browser -->|REST API| APIGW
    APIGW --> Lambda
    Lambda -->|Get Stream URL| KVS
    KVS -->|HLS Video| Browser
    RPi -->|H.264 Stream| KVS

    classDef client fill:#dbeafe,stroke:#1e40af,color:#1e3a8a
    classDef edge fill:#fef3c7,stroke:#b45309,color:#78350f
    classDef auth fill:#ede9fe,stroke:#6d28d9,color:#4c1d95
    classDef api fill:#d1fae5,stroke:#047857,color:#064e3b
    classDef video fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d
    classDef device fill:#e0e7ff,stroke:#4338ca,color:#312e81

    class Browser client
    class CDN,S3 edge
    class Cognito auth
    class APIGW,Lambda api
    class KVS video
    class RPi device
```

## Request Flow

```mermaid
sequenceDiagram
    participant User
    participant App as React App
    participant API as Lambda
    participant KVS as Kinesis Video

    User->>App: Click Play
    App->>API: Request stream URL (JWT)
    API->>KVS: GetHLSStreamingSessionURL
    KVS-->>API: HLS URL
    API-->>App: Stream URL
    App->>KVS: Load HLS manifest
    KVS-->>App: Video segments
    App->>User: Display video
```

## Technology Stack

| Layer | Technology |
|-------|------------|
| Frontend | React 19, TypeScript, Vite, Tailwind CSS |
| Video | hls.js, HLS Protocol |
| Auth | AWS Cognito, Google OAuth |
| API | API Gateway HTTP, Lambda (Python) |
| Video Storage | Kinesis Video Streams |
| Hosting | S3, CloudFront |
| IaC | Terraform, Terragrunt |

## Key Features

| Feature | Implementation |
|---------|---------------|
| Live Streaming | HLS via Kinesis Video Streams |
| Time-Travel | ON_DEMAND playback mode (1-72h history) |
| Authentication | Google OAuth via Cognito |
| Global Delivery | CloudFront CDN |
| Serverless | Lambda functions, pay-per-use |

## Project Structure

```
bagacam/
├── app/                      # React frontend
│   ├── src/
│   │   ├── components/       # UI components
│   │   ├── services/         # API clients
│   │   └── App.tsx
│   └── package.json
├── backend/                  # Lambda functions
│   └── src/handlers/
└── infrastructure/           # Terraform modules
    ├── modules/
    └── environments/dev/
```

## Infrastructure Modules

| Module | Purpose |
|--------|---------|
| `cognito` | User authentication |
| `apigateway-http` | REST API endpoints |
| `lambda` | Backend functions |
| `kinesis-video-stream` | Video ingestion |
| `frontend-hosting` | S3 + CloudFront |
| `kms` | Encryption keys |

## Local Development

```bash
# Frontend
cd app && npm install && npm run dev

# Backend tests
cd backend && pip install -r requirements.txt && pytest

# KVS Proxy (optional)
cd scripts && npm install && npm run proxy
```

## Deployment

Deploy modules in order via Terragrunt:

```bash
cd infrastructure/environments/dev/<module>
terragrunt plan
terragrunt apply
```

Order: `kms` → `cognito` → `lambda` → `apigateway` → `frontend-hosting`
