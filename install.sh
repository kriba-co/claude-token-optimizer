#!/bin/bash
# Claude Token Optimizer — Installer
# Usage:
#   ./install.sh              # Install hooks only (run from anywhere)
#   ./install.sh /path/to/project  # Install hooks + skill into a project

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Step 1: Install hooks (always)
echo "Installing hooks to ~/.claude/hooks/ ..."
mkdir -p ~/.claude/hooks
cp "$SCRIPT_DIR/hooks/"*.sh ~/.claude/hooks/
chmod +x ~/.claude/hooks/*.sh
echo "  Done — 4 hooks installed."

# Step 2: Install skill into project (if path provided)
if [ -n "$1" ]; then
  PROJECT="$1"
  if [ ! -d "$PROJECT" ]; then
    echo "Error: $PROJECT is not a directory."
    exit 1
  fi
  echo "Installing skill into $PROJECT/.claude/skills/token-optimize/ ..."
  mkdir -p "$PROJECT/.claude/skills/token-optimize"
  cp "$SCRIPT_DIR/.claude/skills/token-optimize/SKILL.md" \
     "$PROJECT/.claude/skills/token-optimize/SKILL.md"
  echo "  Done — skill installed."
  echo ""
  echo "Open Claude Code in $PROJECT and run:  /token-optimize setup"
else
  echo ""
  echo "Hooks installed. To add the skill to a project, run:"
  echo "  ./install.sh /path/to/your/project"
fi
