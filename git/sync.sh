#!/usr/bin/env bash
set -u

# Sync all git repositories located in the current working directory
echo "==> Scanning for Git repositories in $(pwd)..."

count=0
synced=0
failed=0

for dir in */; do
  # Skip if no directories matched
  [ -d "$dir" ] || continue

  # Check if directory contains a git repository
  if [ -d "$dir/.git" ]; then
    count=$((count + 1))
    repo_name="${dir%/}"
    echo ""
    echo "[$repo_name]"

    (
      cd "$dir" || exit 1

      # Check for uncommitted changes
      if ! git diff-index --quiet HEAD -- 2>/dev/null; then
        echo "  ⚠️  Warning: Uncommitted changes detected. Skipping pull/push to avoid conflicts."
        exit 0
      fi

      current_branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "")"
      if [ -z "$current_branch" ] || [ "$current_branch" = "HEAD" ]; then
        echo "  ⚠️  Detached HEAD or unknown branch. Skipping."
        exit 0
      fi

      echo "  -> Branch: $current_branch"

      # Pull remote changes
      echo "  -> Pulling..."
      if ! git pull --ff-only; then
        echo "  ❌ Failed to pull (non-fast-forward or remote issue)."
        exit 1
      fi

      # Push local commits
      echo "  -> Pushing..."
      if ! git push; then
        echo "  ❌ Failed to push."
        exit 1
      fi

      echo "  ✅ Synced successfully."
    )
    if [ $? -eq 0 ]; then
      synced=$((synced + 1))
    else
      failed=$((failed + 1))
    fi
  fi
done

echo ""
echo "==> Summary: Processed $count repo(s) ($synced succeeded, $failed failed)."
