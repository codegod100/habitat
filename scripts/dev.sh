#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

log() {
  printf '[dev] %s\n' "$*"
}

if [[ ! -f dev.env ]]; then
  echo "Missing dev.env in $ROOT_DIR" >&2
  exit 1
fi

if ! command -v go >/dev/null 2>&1; then
  echo "go is required to run the backend" >&2
  exit 1
fi

if ! command -v pnpm >/dev/null 2>&1; then
  echo "pnpm is required to run the frontend" >&2
  exit 1
fi

if [[ -z "${TAILSCALE_HOST:-}" ]] && command -v tailscale >/dev/null 2>&1; then
  TAILSCALE_HOST="$(
    tailscale status --json 2>/dev/null \
      | jq -r '.Self.DNSName // empty | sub("\\.$"; "")' 2>/dev/null || true
  )"
  export TAILSCALE_HOST
fi

set -a
source dev.env
set +a

mkdir -p tmp
BACKEND_LOG="$ROOT_DIR/tmp/backend.log"
FRONTEND_LOG="$ROOT_DIR/tmp/frontend.log"

if [[ ! -d node_modules ]]; then
  log "Installing node dependencies"
  pnpm install
fi

log "Building shared TypeScript packages"
pnpm --filter api build
pnpm --filter internal build

cleanup() {
  trap - EXIT INT TERM
  if [[ -n "${BACKEND_PID:-}" ]]; then
    kill "$BACKEND_PID" >/dev/null 2>&1 || true
  fi
}

trap cleanup EXIT INT TERM

log "Starting backend"
log "  DOMAIN=$DOMAIN"
log "  HABITAT_DOMAIN=$HABITAT_DOMAIN"
log "  TAILSCALE_HOST=${TAILSCALE_HOST:-<unset>}"
rm -f "$BACKEND_LOG" "$FRONTEND_LOG"
go run ./cmd/pear >"$BACKEND_LOG" 2>&1 &
BACKEND_PID=$!

sleep 2
if ! kill -0 "$BACKEND_PID" >/dev/null 2>&1; then
  log "Backend exited during startup. Log follows:"
  cat "$BACKEND_LOG" >&2 || true
  exit 1
fi

log "Backend running with pid $BACKEND_PID"
log "Frontend log: $FRONTEND_LOG"
log "Backend log:  $BACKEND_LOG"
log "Starting frontend"
pnpm --dir frontend dev 2>&1 | tee "$FRONTEND_LOG"
