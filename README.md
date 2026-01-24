# RutabagaCam

A webcam streaming app for watching Rutabaga the rabbit, powered by AWS Kinesis Video Streams.

## Project Structure

```
bagacam/
├── app/                    # Vite React frontend
│   ├── components/         # React components
│   ├── services/          # API services (KVS)
│   ├── index.html         # HTML entry point
│   ├── index.tsx          # React entry point
│   ├── App.tsx            # Main App component
│   └── package.json
├── infrastructure/         # Terraform/Terragrunt IAC
│   ├── config/            # App configuration
│   ├── modules/           # Terraform modules
│   └── environments/      # Environment configs
└── scripts/               # Development utilities
    └── kvs-proxy.js       # Local KVS proxy server
```

## Local Development

### Prerequisites

- Node.js 18+
- AWS CLI configured with credentials that have KVS access
- A Raspberry Pi streaming to `raspberry-pi-stream` KVS stream

### Setup

1. Install frontend dependencies:
   ```bash
   cd app
   npm install
   ```

2. Install proxy dependencies:
   ```bash
   cd scripts
   npm install
   ```

### Run Locally

**Option 1: Full local development (with KVS proxy)**

Terminal 1 - Start the KVS proxy:
```bash
cd scripts
npm run proxy
```

Terminal 2 - Start the frontend:
```bash
cd app
npm run dev
```

The app will be available at http://localhost:3000

**Option 2: Frontend only (mock mode)**

If you don't have the KVS stream running, you can still run the frontend:
```bash
cd app
npm run dev
```

The video player will show a placeholder image in this case.

## Environment Variables

Create `app/.env.local` for local development:

```env
# Optional: Custom KVS stream name (default: raspberry-pi-stream)
VITE_KVS_STREAM_NAME=raspberry-pi-stream

# Optional: API base URL for production
VITE_API_BASE_URL=
```

## Deployment

The infrastructure is managed with Terragrunt. See `infrastructure/` for deployment configuration.

### Build for Production

```bash
cd app
npm run build
```

The built files will be in `app/dist/`.

## Architecture

- **Frontend**: React + Vite + TypeScript + Tailwind CSS
- **Video Streaming**: HLS via hls.js, sourced from AWS Kinesis Video Streams
- **Infrastructure**: S3 + CloudFront for static hosting, Cognito for auth
- **Auth**: Google SSO via AWS Cognito (disabled for local dev)
