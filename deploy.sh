#!/bin/bash

set -e

cd "$(dirname "$0")"

echo "=========================================="
echo " Deploying Task Management Application"
echo "=========================================="

echo "[1/5] Validating Docker Compose configuration..."
docker compose config --quiet

echo "[2/5] Pulling latest images from Docker Hub..."
docker compose pull backend frontend

echo "[3/5] Starting application containers..."
docker compose up -d

echo "[4/5] Waiting for backend to become ready..."

BACKEND_READY=false

for attempt in $(seq 1 30); do
    if curl -fsS http://localhost:5000/ > /dev/null 2>&1; then
        BACKEND_READY=true
        break
    fi

    echo "Waiting for backend... ($attempt/30)"
    sleep 2
done

if [ "$BACKEND_READY" = false ]; then
    echo "ERROR: Backend did not become ready."
    docker compose logs --tail 30 backend
    exit 1
fi

echo "Backend is responding successfully."

echo "[5/5] Verifying frontend..."

if curl -fsSI http://localhost:8080/ > /dev/null 2>&1; then
    echo "Frontend is responding successfully."
else
    echo "ERROR: Frontend health check failed."
    docker compose logs --tail 30 frontend
    exit 1
fi

echo ""
echo "Final container status:"
docker compose ps

echo "=========================================="
echo " Deployment completed successfully!"
echo "=========================================="
