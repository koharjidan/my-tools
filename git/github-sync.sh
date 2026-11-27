#!/usr/bin/env bash
set -u

# Synchronize all repositories inside the GitHub folder (or GITHUB_DIR)
GITHUB_DIR="${GITHUB_DIR:-$HOME/Github}"

if [ ! -d "$GITHUB_DIR" ]; then
  echo "Error: Directory '$GITHUB_DIR' does not exist." >&2
  exit 1
fi

# Resolve run-sync executable (PATH or relative script)
RUN_SYNC="$(command -v run-sync || echo "")"
if [ -z "$RUN_SYNC" ]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  RUN_SYNC="$SCRIPT_DIR/run-sync.sh"
fi

echo "==> Starting GitHub sync in: $GITHUB_DIR"

for entry in "$GITHUB_DIR"/*; do
  [ -d "$entry" ] || continue
  repo_name="$(basename "$entry")"

  echo ""
  echo "=========================================="
  echo "Syncing: $repo_name"
  echo "=========================================="

  (
    cd "$entry" || exit 1
    "$RUN_SYNC"
  )
done

echo ""
echo "==> All repositories in $GITHUB_DIR processed."
