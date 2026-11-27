#!/usr/bin/env bash
set -euo pipefail

INSDIR="${INSDIR:-$HOME/.local/bin}"
TOOLS=("sync-git" "run-sync" "github-sync" "setup-hermes" "setup-antigravity" "setup-codex" "composer" "phpbrew")

echo "==> Removing tools from $INSDIR..."

removed_count=0
for tool in "${TOOLS[@]}"; do
  target="$INSDIR/$tool"
  if [ -L "$target" ] || [ -f "$target" ]; then
    rm -v "$target"
    removed_count=$((removed_count + 1))
  fi
done

if [ "$removed_count" -eq 0 ]; then
  echo "No managed tools found in $INSDIR."
else
  echo "==> Successfully removed $removed_count tool(s)."
fi
