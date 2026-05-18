#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

IMAGE_NAME="claude-a2a-agent:test"
CONTAINER_NAME="claude-a2a-test"

# Cleanup helper
cleanup() {
    docker rm -f "$CONTAINER_NAME" >/dev/null 2>&1 || true
}
trap cleanup EXIT

echo "=== Building Docker image ==="
docker build -t "$IMAGE_NAME" .

echo "=== Starting container ==="
docker run -d --name "$CONTAINER_NAME" -p 18000:8000 "$IMAGE_NAME"

# Wait for health endpoint to be ready
for i in {1..30}; do
    if curl -s http://localhost:18000/health | grep -q '"status":"ok"'; then
        echo "=== Health check PASSED ==="
        exit 0
    fi
    sleep 1
done

echo "=== Health check FAILED ==="
exit 1
