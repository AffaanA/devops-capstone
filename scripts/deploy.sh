#!/usr/bin/env bash
# Deploys the capstone app on this server: pull, build, replace container, health check.
# Usage: ./scripts/deploy.sh v3

set -euo pipefail

# ---- Settings ----
APP_NAME="capstone"
IMAGE="capstone-app"
HOST_PORT=80
APP_PORT=5000
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"

# ---- Helper ----
log() {
  echo "[$(date '+%H:%M:%S')] $*"
}

# ---- Check input ----
if [ $# -ne 1 ]; then
  echo "Usage: $0 <version-tag>   e.g. $0 v3"
  exit 1
fi
VERSION="$1"

# ---- 1. Get latest code ----
log "Pulling latest code..."
cd "$REPO_DIR"
git pull

# ---- 2. Build image ----
log "Building image $IMAGE:$VERSION..."
docker build -t "$IMAGE:$VERSION" ./app

# ---- 3. Remove old container if it exists ----
if [ -n "$(docker ps -aq -f name=^${APP_NAME}$)" ]; then
  log "Removing old container..."
  docker rm -f "$APP_NAME"
fi

# ---- 4. Start new container ----
log "Starting $IMAGE:$VERSION..."
docker run -d \
  --name "$APP_NAME" \
  -p "$HOST_PORT:$APP_PORT" \
  --restart unless-stopped \
  -e APP_VERSION="$VERSION" \
  "$IMAGE:$VERSION"

# ---- 5. Health check (retry up to 10 times) ----
log "Running health check..."
for i in {1..10}; do
  if curl -fs "http://localhost:$HOST_PORT/health" > /dev/null; then
    log "Deploy OK: $VERSION is live"
    exit 0
  fi
  log "Not ready yet (attempt $i/10)..."
  sleep 2
done

log "Deploy FAILED: health check did not pass"
docker logs --tail 20 "$APP_NAME"
exit 1
