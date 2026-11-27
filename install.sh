#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSDIR="${INSDIR:-$HOME/.local/bin}"

echo "==> Installing tools into $INSDIR..."
mkdir -p "$INSDIR"

# Ensure all scripts have execute permissions
chmod +x "$REPO_DIR"/git/*.sh
[ -d "$REPO_DIR/ai" ] && chmod +x "$REPO_DIR"/ai/*.sh
[ -f "$REPO_DIR/php/composer.phar" ] && chmod +x "$REPO_DIR/php/composer.phar"
[ -f "$REPO_DIR/php/phpbrew.phar" ] && chmod +x "$REPO_DIR/php/phpbrew.phar"

# Create symlinks
ln -sf "$REPO_DIR/git/sync.sh" "$INSDIR/sync-git"
ln -sf "$REPO_DIR/git/run-sync.sh" "$INSDIR/run-sync"
ln -sf "$REPO_DIR/git/github-sync.sh" "$INSDIR/github-sync"

if [ -f "$REPO_DIR/ai/setup-hermes.sh" ]; then
  ln -sf "$REPO_DIR/ai/setup-hermes.sh" "$INSDIR/setup-hermes"
fi

if [ -f "$REPO_DIR/ai/setup-antigravity.sh" ]; then
  ln -sf "$REPO_DIR/ai/setup-antigravity.sh" "$INSDIR/setup-antigravity"
fi

if [ -f "$REPO_DIR/ai/setup-codex.sh" ]; then
  ln -sf "$REPO_DIR/ai/setup-codex.sh" "$INSDIR/setup-codex"
fi

if [ -f "$REPO_DIR/php/composer.phar" ]; then
  ln -sf "$REPO_DIR/php/composer.phar" "$INSDIR/composer"
fi

if [ -f "$REPO_DIR/php/phpbrew.phar" ]; then
  ln -sf "$REPO_DIR/php/phpbrew.phar" "$INSDIR/phpbrew"
fi

echo "==> Installation complete!"
echo "    Installed symlinks in $INSDIR:"
echo "      - sync-git     -> $REPO_DIR/git/sync.sh"
echo "      - run-sync     -> $REPO_DIR/git/run-sync.sh"
echo "      - github-sync  -> $REPO_DIR/git/github-sync.sh"
[ -f "$REPO_DIR/ai/setup-hermes.sh" ] && echo "      - setup-hermes      -> $REPO_DIR/ai/setup-hermes.sh"
[ -f "$REPO_DIR/ai/setup-antigravity.sh" ] && echo "      - setup-antigravity -> $REPO_DIR/ai/setup-antigravity.sh"
[ -f "$REPO_DIR/ai/setup-codex.sh" ] && echo "      - setup-codex       -> $REPO_DIR/ai/setup-codex.sh"
[ -f "$REPO_DIR/php/composer.phar" ] && echo "      - composer    -> $REPO_DIR/php/composer.phar"
[ -f "$REPO_DIR/php/phpbrew.phar" ] && echo "      - phpbrew     -> $REPO_DIR/php/phpbrew.phar"

if [[ ":$PATH:" != *":$INSDIR:"* ]]; then
  echo ""
  echo "⚠️  Note: $INSDIR is not currently in your PATH."
  echo "    You can add it to your ~/.bashrc or ~/.zshrc:"
  echo "      export PATH=\"$INSDIR:\$PATH\""
fi
