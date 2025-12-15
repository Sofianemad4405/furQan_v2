#!/bin/bash
# Script to run the Whisper transcription server

# Ensure we are in the project root or adjust path
if [ -d "whisper_service" ]; then
    cd whisper_service
fi

# Check if uvicorn is installed
if ! command -v uvicorn &> /dev/null; then
    echo "Error: uvicorn is not installed. Please install it or activate your virtual environment."
    exit 1
fi

echo "Starting Whisper Server on port 8001..."
uvicorn whisper_server:app --host 0.0.0.0 --port 8001
