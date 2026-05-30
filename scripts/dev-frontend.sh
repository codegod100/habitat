#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

mkdir -p "$ROOT_DIR/tmp"
exec > >(tee -a "$ROOT_DIR/tmp/frontend.log") 2>&1

trap 'status=$?; echo "[frontend] failed with status $status"; exit $status' ERR

echo "[frontend] boot"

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

if [[ ! -d "$ROOT_DIR/node_modules" ]]; then
  echo "[frontend] installing node dependencies"
  pnpm install
fi

echo "[frontend] building shared TypeScript packages"
pnpm --filter api build
pnpm --filter internal build

echo "[frontend] starting"
exec pnpm --dir frontend dev
