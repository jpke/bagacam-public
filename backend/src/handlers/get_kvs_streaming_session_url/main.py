import os
import json
import boto3
import traceback
from aws_lambda_powertools import Logger, Tracer
from aws_lambda_powertools.utilities.typing import LambdaContext
from botocore.exceptions import ClientError

logger = Logger(service="get-kvs-streaming-url")
tracer = Tracer(service="get-kvs-streaming-url")

DEFAULT_STREAM_NAME = os.environ.get("DEFAULT_KVS_STREAM_NAME", "baseline-app-dev-default-stream")

@logger.inject_lambda_context
@tracer.capture_lambda_handler
def handler(event, context: LambdaContext):
    # Log only essential event information
    logger.info("Received event", extra={"path": event.get("path"), "method": event.get("httpMethod")})
    
    try:
        # Get user ID from JWT claims for logging/auditing
        try:
            user_id = event["requestContext"]["authorizer"]["jwt"]["claims"]["sub"]
            logger.info(f"User ID: {user_id}")
        except KeyError as e:
            logger.error(f"Missing authorization data: {str(e)}")
            return {
                "statusCode": 401,
                "headers": {
                    "Content-Type": "application/json",
                    "Access-Control-Allow-Origin": "*",
                    "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                    "Access-Control-Allow-Methods": "GET,OPTIONS"
                },
                "body": json.dumps({"message": "Unauthorized - missing required claims"})
            }
        
        # Get stream name and optional timestamp parameters from query parameters
        query_params = event.get("queryStringParameters") or {}
        stream_name = query_params.get("streamName", DEFAULT_STREAM_NAME)
        start_timestamp = query_params.get("startTimestamp")
        end_timestamp = query_params.get("endTimestamp")

        # Determine if this is a historical playback request
        is_historical = start_timestamp is not None and end_timestamp is not None

        logger.info(f"Requesting streaming URL for stream: {stream_name}, historical: {is_historical}")
        
        # Initialize Kinesis Video client
        kvs_client = boto3.client("kinesisvideo")
        
        # Get data endpoint for HLS streaming
        try:
            data_endpoint_response = kvs_client.get_data_endpoint(
                StreamName=stream_name,
                APIName="GET_HLS_STREAMING_SESSION_URL"
            )
            data_endpoint = data_endpoint_response["DataEndpoint"]
            logger.info(f"Got data endpoint: {data_endpoint}")
        except ClientError as e:
            error_code = e.response["Error"]["Code"]
            if error_code == "ResourceNotFoundException":
                logger.error(f"Stream not found: {stream_name}")
                return {
                    "statusCode": 404,
                    "headers": {
                        "Content-Type": "application/json",
                        "Access-Control-Allow-Origin": "*",
                        "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                        "Access-Control-Allow-Methods": "GET,OPTIONS"
                    },
                    "body": json.dumps({"message": f"Stream not found: {stream_name}"})
                }
            else:
                logger.error(f"Error getting data endpoint: {str(e)}")
                return {
                    "statusCode": 500,
                    "headers": {
                        "Content-Type": "application/json",
                        "Access-Control-Allow-Origin": "*",
                        "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                        "Access-Control-Allow-Methods": "GET,OPTIONS"
                    },
                    "body": json.dumps({"message": "Error getting data endpoint", "details": str(e)})
                }
        
        # Create KVS archived media client with the data endpoint
        kvs_archived_media_client = boto3.client(
            "kinesis-video-archived-media",
            endpoint_url=data_endpoint
        )
        
        # Get HLS streaming session URL
        try:
            # Build request parameters based on playback mode
            if is_historical:
                # ON_DEMAND mode for historical playback with timestamp range
                from datetime import datetime
                start_ts = datetime.fromtimestamp(int(start_timestamp) / 1000)
                end_ts = datetime.fromtimestamp(int(end_timestamp) / 1000)

                logger.info(f"Historical playback: {start_ts.isoformat()} to {end_ts.isoformat()}")

                streaming_response = kvs_archived_media_client.get_hls_streaming_session_url(
                    StreamName=stream_name,
                    PlaybackMode="ON_DEMAND",
                    HLSFragmentSelector={
                        "FragmentSelectorType": "SERVER_TIMESTAMP",
                        "TimestampRange": {
                            "StartTimestamp": start_ts,
                            "EndTimestamp": end_ts
                        }
                    },
                    ContainerFormat="FRAGMENTED_MP4",
                    DiscontinuityMode="ALWAYS",
                    DisplayFragmentTimestamp="ALWAYS",
                    Expires=3600
                )
                playback_mode = "ON_DEMAND"
            else:
                # LIVE mode for real-time streaming
                streaming_response = kvs_archived_media_client.get_hls_streaming_session_url(
                    StreamName=stream_name,
                    PlaybackMode="LIVE",
                    HLSFragmentSelector={
                        "FragmentSelectorType": "SERVER_TIMESTAMP"
                    },
                    ContainerFormat="FRAGMENTED_MP4",
                    DiscontinuityMode="ALWAYS",
                    DisplayFragmentTimestamp="ALWAYS",
                    MaxMediaPlaylistFragmentResults=1000,
                    Expires=3600
                )
                playback_mode = "LIVE"

            streaming_url = streaming_response["HLSStreamingSessionURL"]
            logger.info(f"Successfully generated HLS streaming URL in {playback_mode} mode")

            return {
                "statusCode": 200,
                "headers": {
                    "Content-Type": "application/json",
                    "Access-Control-Allow-Origin": "*",
                    "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                    "Access-Control-Allow-Methods": "GET,OPTIONS"
                },
                "body": json.dumps({
                    "streamingUrl": streaming_url,
                    "streamName": stream_name,
                    "playbackMode": playback_mode,
                    "startTimestamp": int(start_timestamp) if start_timestamp else None,
                    "endTimestamp": int(end_timestamp) if end_timestamp else None,
                    "expiresIn": 3600
                })
            }
            
        except ClientError as e:
            error_code = e.response["Error"]["Code"]
            logger.error(f"Error getting HLS streaming URL: {str(e)}")
            
            if error_code == "ResourceNotFoundException":
                return {
                    "statusCode": 404,
                    "headers": {
                        "Content-Type": "application/json",
                        "Access-Control-Allow-Origin": "*",
                        "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                        "Access-Control-Allow-Methods": "GET,OPTIONS"
                    },
                    "body": json.dumps({"message": f"No media available for stream: {stream_name}"})
                }
            else:
                return {
                    "statusCode": 500,
                    "headers": {
                        "Content-Type": "application/json",
                        "Access-Control-Allow-Origin": "*",
                        "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                        "Access-Control-Allow-Methods": "GET,OPTIONS"
                    },
                    "body": json.dumps({"message": "Error getting streaming URL", "details": str(e)})
                }
            
    except Exception as e:
        # Catch and log all other exceptions
        logger.error(f"Unhandled exception: {str(e)}")
        logger.error(traceback.format_exc())
        return {
            "statusCode": 500,
            "headers": {
                "Content-Type": "application/json",
                "Access-Control-Allow-Origin": "*",
                "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                "Access-Control-Allow-Methods": "GET,OPTIONS"
            },
            "body": json.dumps({"message": "Internal server error", "details": str(e)})
        } 