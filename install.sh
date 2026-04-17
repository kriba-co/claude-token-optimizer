#!/bin/bash
# Claude Token Optimizer — Clean Installer
# Usage:
#   ./install.sh                    # Install hooks only (machine-wide)
#   ./install.sh /path/to/project   # Install hooks + skill into a project
#
# Always does a clean install: removes any previous version first,
# then installs fresh. Safe to run repeatedly.

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
HOOKS_DIR="$HOME/.claude/hooks"
HOOK_FILES=(
  "filter-test-output.sh"
  "filter-build-output.sh"
  "filter-log-output.sh"
  "auto-format.sh"
)

echo "Claude Token Optimizer — Clean Install"
echo "======================================="
echo ""

# Step 1: Remove old hooks
echo "[1/3] Cleaning old hooks from $HOOKS_DIR ..."
for hook in "${HOOK_FILES[@]}"; do
  if [ -f "$HOOKS_DIR/$hook" ]; then
    rm "$HOOKS_DIR/$hook"
    echo "  Removed $hook"
  fi
done
echo "  Clean."

# Step 2: Install fresh hooks
echo "[2/3] Installing hooks to $HOOKS_DIR ..."
mkdir -p "$HOOKS_DIR"
cp "$SCRIPT_DIR/hooks/"*.sh "$HOOKS_DIR/"
chmod +x "$HOOKS_DIR/"*.sh
echo "  Installed ${#HOOK_FILES[@]} hooks."

# Step 3: Install skill into project (if path provided)
if [ -n "$1" ]; then
  PROJECT="$1"
  if [ ! -d "$PROJECT" ]; then
    echo "Error: $PROJECT is not a directory."
    exit 1
  fi

  SKILL_DIR="$PROJECT/.claude/skills/token-optimize"

  echo "[3/3] Installing skill into $SKILL_DIR ..."

  # Remove old skill completely
  if [ -d "$SKILL_DIR" ]; then
    rm -rf "$SKILL_DIR"
    echo "  Removed old skill."
  fi

  # Install fresh
  mkdir -p "$SKILL_DIR"
  cp "$SCRIPT_DIR/.claude/skills/token-optimize/SKILL.md" "$SKILL_DIR/SKILL.md"
  echo "  Installed SKILL.md."

  echo ""
  echo "Done. Open Claude Code in $PROJECT and run:"
  echo ""
  echo "  /token-optimize setup"
  echo ""
else
  echo "[3/3] Skipped — no project path provided."
  echo ""
  echo "Hooks are installed. To add the skill to a project:"
  echo ""
  echo "  $0 /path/to/your/project"
  echo ""
fi
