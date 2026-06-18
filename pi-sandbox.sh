#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="${1:-$PWD}"
IMAGE="${PI_SANDBOX_IMAGE:-pi-sandbox:0.79.6}"

if ! colima status >/dev/null 2>&1; then
  colima start --cpu 6 --memory 12 --disk 80
fi

if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
  docker build -t "$IMAGE" -f "$SCRIPT_DIR/Dockerfile.pi" "$SCRIPT_DIR"
fi

docker run --rm -it \
  -v "$PROJECT_DIR:/workspace" \
  -v "$SCRIPT_DIR/.pi-agent-container:/root/.pi/agent" \
  -w /workspace \
  "$IMAGE"
