#!/usr/bin/env node

/**
 * Local development proxy for KVS streaming URL generation.
 *
 * This proxy runs locally and generates HLS streaming URLs directly using AWS SDK,
 * bypassing the need for authentication during local development.
 *
 * Requirements:
 * - AWS credentials configured (via AWS CLI, env vars, or ~/.aws/credentials)
 * - @aws-sdk/client-kinesis-video and @aws-sdk/client-kinesis-video-archived-media packages
 *
 * Usage:
 *   node scripts/kvs-proxy.js
 *
 * The proxy listens on port 3001 and provides:
 *   GET /api/kvs/stream-url?streamName=<stream-name>
 */

import http from 'http';
import { URL } from 'url';

// Dynamic import for AWS SDK (will install if needed)
let KinesisVideo, KinesisVideoArchivedMedia;

async function loadAwsSdk() {
  try {
    const kv = await import('@aws-sdk/client-kinesis-video');
    const kvam = await import('@aws-sdk/client-kinesis-video-archived-media');
    KinesisVideo = kv.KinesisVideoClient;
    KinesisVideoArchivedMedia = kvam.KinesisVideoArchivedMediaClient;
    return {
      GetDataEndpointCommand: kv.GetDataEndpointCommand,
      GetHLSStreamingSessionURLCommand: kvam.GetHLSStreamingSessionURLCommand,
    };
  } catch (error) {
    console.error('AWS SDK not found. Please install it:');
    console.error('  npm install @aws-sdk/client-kinesis-video @aws-sdk/client-kinesis-video-archived-media');
    process.exit(1);
  }
}

const PORT = process.env.PROXY_PORT || 3001;
const AWS_REGION = process.env.AWS_REGION || 'us-east-1';
const DEFAULT_STREAM_NAME = process.env.KVS_STREAM_NAME || 'raspberry-pi-stream';

/**
 * Validates the stream name to prevent injection attacks and ensure AWS compliance.
 * AWS Stream names must:
 * - Be 1-256 characters long
 * - Contain only alphanumeric characters, hyphens, underscores, and periods
 */
function isValidStreamName(name) {
  if (!name || typeof name !== 'string') return false;
  if (name.length < 1 || name.length > 256) return false;
  // Regex: alphanumeric, hyphen, underscore, period
  return /^[a-zA-Z0-9_.-]+$/.test(name);
}

/**
 * Get HLS streaming URL for live or historical playback
 * @param {string} streamName - Name of the KVS stream
 * @param {Object} options - Optional parameters for historical playback
 * @param {number} options.startTimestamp - Start time in milliseconds (for ON_DEMAND mode)
 * @param {number} options.endTimestamp - End time in milliseconds (for ON_DEMAND mode)
 */
async function getHlsStreamingUrl(streamName, options = {}) {
  const { GetDataEndpointCommand, GetHLSStreamingSessionURLCommand } = await loadAwsSdk();
  const { startTimestamp, endTimestamp } = options;

  const kinesisVideo = new KinesisVideo({ region: AWS_REGION });

  // Get the data endpoint for HLS
  const dataEndpointResponse = await kinesisVideo.send(
    new GetDataEndpointCommand({
      StreamName: streamName,
      APIName: 'GET_HLS_STREAMING_SESSION_URL',
    })
  );

  const dataEndpoint = dataEndpointResponse.DataEndpoint;
  console.log(`Got data endpoint: ${dataEndpoint}`);

  // Create archived media client with the data endpoint
  const kinesisVideoArchivedMedia = new KinesisVideoArchivedMedia({
    region: AWS_REGION,
    endpoint: dataEndpoint,
  });

  // Determine playback mode based on timestamps
  const isHistorical = startTimestamp && endTimestamp;
  const playbackMode = isHistorical ? 'ON_DEMAND' : 'LIVE';

  console.log(`Playback mode: ${playbackMode}${isHistorical ? ` (${new Date(startTimestamp).toISOString()} to ${new Date(endTimestamp).toISOString()})` : ''}`);

  // Build the request parameters
  const hlsParams = {
    StreamName: streamName,
    PlaybackMode: playbackMode,
    ContainerFormat: 'FRAGMENTED_MP4',
    DiscontinuityMode: 'ALWAYS',
    DisplayFragmentTimestamp: 'ALWAYS',
    Expires: 3600, // 1 hour
  };

  // Add fragment selector based on playback mode
  if (isHistorical) {
    hlsParams.HLSFragmentSelector = {
      FragmentSelectorType: 'SERVER_TIMESTAMP',
      TimestampRange: {
        StartTimestamp: new Date(startTimestamp),
        EndTimestamp: new Date(endTimestamp),
      },
    };
  } else {
    hlsParams.HLSFragmentSelector = {
      FragmentSelectorType: 'SERVER_TIMESTAMP',
    };
    hlsParams.MaxMediaPlaylistFragmentResults = 1000;
  }

  // Get HLS streaming session URL
  const hlsResponse = await kinesisVideoArchivedMedia.send(
    new GetHLSStreamingSessionURLCommand(hlsParams)
  );

  return {
    streamingUrl: hlsResponse.HLSStreamingSessionURL,
    streamName,
    playbackMode,
    startTimestamp: startTimestamp || null,
    endTimestamp: endTimestamp || null,
    expiresIn: 3600,
  };
}

function sendJson(res, statusCode, data) {
  res.writeHead(statusCode, {
    'Content-Type': 'application/json',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization',
  });
  res.end(JSON.stringify(data));
}

const server = http.createServer(async (req, res) => {
  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    res.writeHead(204, {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    });
    res.end();
    return;
  }

  const url = new URL(req.url, `http://localhost:${PORT}`);

  // Support both local dev path and production API path
  if ((url.pathname === '/api/kvs/stream-url' || url.pathname === '/v1/videos/stream-url') && req.method === 'GET') {
    const streamName = url.searchParams.get('streamName') || DEFAULT_STREAM_NAME;
    const startTimestamp = url.searchParams.get('startTimestamp');
    const endTimestamp = url.searchParams.get('endTimestamp');

    console.log(`Requesting streaming URL for stream: ${streamName}`);

    // Security: Input Validation
    if (!isValidStreamName(streamName)) {
      console.error(`Invalid stream name detected: ${streamName}`);
      sendJson(res, 400, {
        message: 'Invalid stream name. Must be alphanumeric, hyphen, underscore, or period.',
        error: 'ValidationError'
      });
      return;
    }

    // Build options for historical playback
    const options = {};
    if (startTimestamp && endTimestamp) {
      options.startTimestamp = parseInt(startTimestamp, 10);
      options.endTimestamp = parseInt(endTimestamp, 10);
    }

    try {
      const result = await getHlsStreamingUrl(streamName, options);
      console.log('Successfully generated HLS streaming URL');
      sendJson(res, 200, result);
    } catch (error) {
      console.error('Error getting streaming URL:', error.message);

      if (error.name === 'ResourceNotFoundException') {
        sendJson(res, 404, {
          message: 'Stream not found',
          error: 'ResourceNotFoundException',
        });
      } else {
        // Security: Mask internal error details
        sendJson(res, 500, {
          message: 'Error getting streaming URL',
          error: 'InternalServerError',
        });
      }
    }
    return;
  }

  if (url.pathname === '/health') {
    sendJson(res, 200, { status: 'ok' });
    return;
  }

  sendJson(res, 404, { message: 'Not found' });
});

server.listen(PORT, () => {
  console.log(`
╔════════════════════════════════════════════════════════════╗
║           KVS Development Proxy Server                     ║
╠════════════════════════════════════════════════════════════╣
║  Server running on http://localhost:${PORT}                   ║
║                                                            ║
║  Endpoints:                                                ║
║    GET /api/kvs/stream-url?streamName=<name>               ║
║    GET /health                                             ║
║                                                            ║
║  Default stream: ${DEFAULT_STREAM_NAME.padEnd(36)}║
║  AWS Region: ${AWS_REGION.padEnd(42)}║
╚════════════════════════════════════════════════════════════╝
  `);
});
