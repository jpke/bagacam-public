# BagaCam

A serverless video streaming application for live and time-travel playback from a Raspberry Pi camera.

## Architecture

```mermaid
flowchart LR
    RPi[Raspberry Pi] -->|H.264| KVS[Kinesis Video]
    KVS -->|HLS| Browser[React App]
    Browser -->|JWT| API[Lambda]
    API --> KVS
    CDN[CloudFront] --> Browser
```

> See [ARCHITECTURE.md](ARCHITECTURE.md) for detailed diagrams and technical documentation.

## Features

- **Live Streaming** - Real-time video from Raspberry Pi camera via HLS
- **Time-Travel Playback** - Browse recordings from 1-72 hours in the past
- **Serverless Backend** - AWS Lambda functions with API Gateway
- **OAuth Authentication** - Google sign-in via AWS Cognito
- **Infrastructure as Code** - Terraform/Terragrunt deployment

## Tech Stack

| Layer | Technologies |
|-------|-------------|
| Frontend | React 19, TypeScript, Vite, Tailwind CSS, hls.js |
| Backend | Python 3.11, AWS Lambda, API Gateway |
| Video | AWS Kinesis Video Streams, HLS Protocol |
| Auth | AWS Cognito, Google OAuth |
| Hosting | S3, CloudFront |
| IaC | Terraform, Terragrunt |

## Project Structure

```
bagacam/
├── app/                 # React frontend
├── backend/             # Lambda functions
├── infrastructure/      # Terraform modules
└── scripts/             # Development utilities
```

## Local Development

### Prerequisites

- Node.js 18+
- Python 3.11+
- AWS CLI configured
- Raspberry Pi streaming to KVS

### Setup

```bash
# Frontend
cd app && npm install && npm run dev

# KVS Proxy (optional)
cd scripts && npm install && npm run proxy

# Backend tests
cd backend && pip install -r requirements.txt && pytest
```

The app runs at http://localhost:3000

### Environment Variables

Create `app/.env.local`:

```env
VITE_KVS_STREAM_NAME=raspberry-pi-stream
VITE_API_BASE_URL=
```

## Deployment

Infrastructure is deployed via Terragrunt:

```bash
cd infrastructure/environments/dev/<module>
terragrunt plan
terragrunt apply
```

Deploy modules in order: `kms` → `cognito` → `lambda` → `apigateway` → `frontend-hosting`

### Production Build

```bash
cd app
npm run build  # Output: app/dist/
```
