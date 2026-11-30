#!/bin/bash
# Software Factory Plugin — Unix/macOS/WSL Setup
# Run from the plugin directory: ./install.sh
# Or install into another project: ./install.sh --target /path/to/project

set -euo pipefail

PLUGIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FACTORY_HOME="$PLUGIN_DIR"
TARGET_PROJECT=""

# Parse args
while [[ $# -gt 0 ]]; do
  case $1 in
    --target) TARGET_PROJECT="$2"; shift 2 ;;
    *) echo "Unknown argument: $1"; exit 1 ;;
  esac
done

echo ""
echo "Software Factory Plugin — Setup"
echo "================================"
echo ""

# --- Create required directories ---
mkdir -p "$PLUGIN_DIR/output"
mkdir -p "$PLUGIN_DIR/config"
echo "  Created: output/ and config/"

# --- Initialize repos.json if missing ---
if [ ! -f "$PLUGIN_DIR/config/repos.json" ] || [ ! -s "$PLUGIN_DIR/config/repos.json" ]; then
  echo '{"repos":[]}' > "$PLUGIN_DIR/config/repos.json"
  echo "  Created: config/repos.json"
fi

# --- Set FACTORY_HOME in shell profile ---
SHELL_PROFILE=""
if [ -f "$HOME/.zshrc" ]; then
  SHELL_PROFILE="$HOME/.zshrc"
elif [ -f "$HOME/.bashrc" ]; then
  SHELL_PROFILE="$HOME/.bashrc"
elif [ -f "$HOME/.bash_profile" ]; then
  SHELL_PROFILE="$HOME/.bash_profile"
fi

if [ -n "$SHELL_PROFILE" ]; then
  # Remove old entry if present
  grep -v "FACTORY_HOME" "$SHELL_PROFILE" > "$SHELL_PROFILE.tmp" && mv "$SHELL_PROFILE.tmp" "$SHELL_PROFILE"
  echo "export FACTORY_HOME=\"$FACTORY_HOME\"" >> "$SHELL_PROFILE"
  echo "  FACTORY_HOME added to $SHELL_PROFILE"
else
  echo "  WARNING: Could not detect shell profile. Add this manually:"
  echo "    export FACTORY_HOME=\"$FACTORY_HOME\""
fi

export FACTORY_HOME

# --- Embed mode: copy .claude/ into another project ---
if [ -n "$TARGET_PROJECT" ]; then
  if [ ! -d "$TARGET_PROJECT" ]; then
    echo ""
    echo "  ERROR: Target project not found: $TARGET_PROJECT"
    exit 1
  fi

  echo ""
  echo "  Installing into: $TARGET_PROJECT"

  for subdir in agents commands skills; do
    src="$PLUGIN_DIR/.claude/$subdir"
    dst="$TARGET_PROJECT/.claude/$subdir"
    if [ -d "$src" ]; then
      mkdir -p "$dst"
      cp -r "$src/." "$dst/"
      echo "    Copied .claude/$subdir/"
    fi
  done

  # Copy CLAUDE.md only if target project doesn't have one
  if [ -f "$PLUGIN_DIR/CLAUDE.md" ] && [ ! -f "$TARGET_PROJECT/CLAUDE.md" ]; then
    cp "$PLUGIN_DIR/CLAUDE.md" "$TARGET_PROJECT/CLAUDE.md"
    echo "    Copied CLAUDE.md"
  fi

  echo ""
  echo "  Embed complete. FACTORY_HOME still points to: $FACTORY_HOME"
  echo "  Run Claude Code from $TARGET_PROJECT — /factory and /planner will be available."
fi

echo ""
echo "Setup complete."
echo ""
echo "Next steps:"
echo "  1. Restart your terminal (or run: source $SHELL_PROFILE)"
echo "  2. Run Claude Code from this directory: $FACTORY_HOME"
echo "  3. Register a repo: /factory add owner/repo"
echo "  4. Edit config/repos.json to set local_path for the repo"
echo ""
