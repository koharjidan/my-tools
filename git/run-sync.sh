#!/usr/bin/env bash
set -euo pipefail

# Resolve sync-git executable (PATH or relative script)
SYNC_BIN="$(command -v sync-git || echo "")"
if [ -z "$SYNC_BIN" ]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  SYNC_BIN="$SCRIPT_DIR/sync.sh"
fi

# Run with ssh-agent if no SSH agent is present
if [ -z "${SSH_AUTH_SOCK:-}" ]; then
  exec ssh-agent bash -c "ssh-add < /dev/null 2>/dev/null || true; \"$SYNC_BIN\""
else
  # If ssh-agent is already running, try to ensure keys are loaded without prompt failure
  ssh-add -l >/dev/null 2>&1 || ssh-add < /dev/null 2>/dev/null || true
  exec "$SYNC_BIN"
fi
