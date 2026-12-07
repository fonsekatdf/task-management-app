#!/bin/bash
set -e

# Move to the project directory
cd "$(dirname "$0")"

echo "=================================="
echo " Deploying Task Management App"
echo "=================================="

echo "[1/4] Validating Docker Compose..."
docker compose config --quiet

echo "[2/4] Building and starting services..."
docker compose up -d --build

echo "[3/4] Checking running containers..."
docker compose ps

echo "[4/4] Verifying application..."

if curl -fsS http://localhost:5000/ > /dev/null; then
    echo "Backend is responding successfully."
else
    echo "Backend health check failed."
    exit 1
fi

if curl -fsSI http://localhost:8080/ > /dev/null; then
    echo "Frontend is responding successfully."
else
    echo "Frontend health check failed."
    exit 1
fi

echo "=================================="
echo " Deployment completed successfully!"
echo "=================================="

