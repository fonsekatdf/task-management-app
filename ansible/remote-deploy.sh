#!/usr/bin/env bash
set -Eeuo pipefail

APP_DIR="/opt/task-management-app"
SOURCE_DIR="/opt/task-management-source"

BACKEND_IMAGE="fonsekatdf/task-management-backend"
FRONTEND_IMAGE="fonsekatdf/task-management-frontend"

IMAGE_TAG="${1:?Usage: remote-deploy.sh <git-commit-tag>}"

# Run Docker commands with the permissions verified on Azure.
docker_cmd() {
    sudo -n env \
        BACKEND_IMAGE="${BACKEND_IMAGE:-}" \
        FRONTEND_IMAGE="${FRONTEND_IMAGE:-}" \
        docker "$@"
}

echo "======================================"
echo "Starting deployment: $IMAGE_TAG"
echo "======================================"

# Verify deployment directories and files.
test -d "$SOURCE_DIR/backend"
test -d "$SOURCE_DIR/frontend"
test -f "$APP_DIR/.env"
test -f "$SOURCE_DIR/docker-compose.prod.yml"

cd "$SOURCE_DIR"

echo "Building backend image..."
docker_cmd build \
    -t "${BACKEND_IMAGE}:${IMAGE_TAG}" \
    -t "${BACKEND_IMAGE}:latest" \
    ./backend

echo "Building frontend image..."
docker_cmd build \
    -t "${FRONTEND_IMAGE}:${IMAGE_TAG}" \
    -t "${FRONTEND_IMAGE}:latest" \
    ./frontend

echo "Pushing versioned images and latest tags..."

docker_cmd push "${BACKEND_IMAGE}:${IMAGE_TAG}"
docker_cmd push "${BACKEND_IMAGE}:latest"

docker_cmd push "${FRONTEND_IMAGE}:${IMAGE_TAG}"
docker_cmd push "${FRONTEND_IMAGE}:latest"

echo "Updating production Compose file..."

cp "$SOURCE_DIR/docker-compose.prod.yml" \
   "$APP_DIR/docker-compose.yml"

chmod 644 "$APP_DIR/docker-compose.yml"

export BACKEND_IMAGE="${BACKEND_IMAGE}:${IMAGE_TAG}"
export FRONTEND_IMAGE="${FRONTEND_IMAGE}:${IMAGE_TAG}"

cd "$APP_DIR"

echo "Validating production Compose configuration..."

docker_cmd compose config --quiet

echo "Pulling new application images..."

docker_cmd compose pull backend frontend

echo "Deploying backend and frontend only..."

docker_cmd compose up -d --no-deps backend frontend

echo "Waiting for frontend..."

for attempt in $(seq 1 12); do
    if curl --fail --silent http://localhost/ > /dev/null; then
        break
    fi

    if [ "$attempt" -eq 12 ]; then
        echo "Frontend health check failed."
        exit 1
    fi

    sleep 5
done

echo "Checking API routing..."

API_STATUS=$(curl --silent --output /dev/null \
    --write-out '%{http_code}' \
    http://localhost/api/tasks)

if [[ "$API_STATUS" != "401" && "$API_STATUS" != "200" ]]; then
    echo "API health check failed: HTTP $API_STATUS"
    exit 1
fi

echo "API routing verified: HTTP $API_STATUS"

echo "Final container status..."

docker_cmd compose ps

echo "======================================"
echo "Deployment completed successfully!"
echo "Image tag: $IMAGE_TAG"
echo "======================================"
