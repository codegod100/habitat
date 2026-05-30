#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR/cmd/pear"

mkdir -p "$ROOT_DIR/tmp"
exec > >(tee -a "$ROOT_DIR/tmp/backend.log") 2>&1

trap 'status=$?; echo "[backend] failed with status $status"; exit $status' ERR

echo "[backend] boot"

if [[ -z "${TAILSCALE_HOST:-}" ]] && command -v tailscale >/dev/null 2>&1; then
  TAILSCALE_HOST="$(
    tailscale status --json 2>/dev/null \
      | jq -r '.Self.DNSName // empty | sub("\\.$"; "")' 2>/dev/null || true
  )"
  export TAILSCALE_HOST
fi

set -a
source "$ROOT_DIR/dev.env"
set +a

echo "[backend] DOMAIN=$DOMAIN"
echo "[backend] HABITAT_DOMAIN=$HABITAT_DOMAIN"
exec go run .
