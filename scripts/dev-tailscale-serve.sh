#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

mkdir -p "$ROOT_DIR/tmp"
exec > >(tee -a "$ROOT_DIR/tmp/tailscale-serve.log") 2>&1

trap 'status=$?; echo "[tailscale] failed with status $status"; exit $status' ERR

echo "[tailscale] boot"

if ! tailscale status --json >/dev/null 2>&1; then
  echo "[tailscale] not connected; skipping"
  exit 0
fi

host="$(
  tailscale status --json \
    | jq -r '.Self.DNSName // empty | sub("\\.$"; "")'
)"

if [[ -z "$host" ]]; then
  echo "[tailscale] could not determine dns name; skipping"
  exit 0
fi

echo "[tailscale] configuring https://$host and https://$host:8443"
if ! tailscale serve --https=443 http://127.0.0.1:6000; then
  echo "[tailscale] frontend serve failed; continuing"
  echo "[tailscale] run: sudo tailscale set --operator=$USER"
  exit 0
fi

if ! tailscale serve --https=8443 http://127.0.0.1:8000; then
  echo "[tailscale] backend serve failed; continuing"
  echo "[tailscale] run: sudo tailscale set --operator=$USER"
  exit 0
fi
