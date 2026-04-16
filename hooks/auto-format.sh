#!/bin/bash
# Auto-formats files after Claude edits them, preventing token spend on formatting
input=$(cat)
file=$(echo "$input" | jq -r '.tool_input.file_path // empty' 2>/dev/null)

if [ -z "$file" ]; then
  exit 0
fi

ext="${file##*.}"

case "$ext" in
  js|jsx|ts|tsx|json|css|scss|md|html|vue|svelte)
    if command -v npx &>/dev/null && [ -f "$(git rev-parse --show-toplevel 2>/dev/null)/node_modules/.bin/prettier" ]; then
      npx prettier --write "$file" 2>/dev/null
    fi
    ;;
  py)
    if command -v ruff &>/dev/null; then
      ruff format "$file" 2>/dev/null
    elif command -v black &>/dev/null; then
      black --quiet "$file" 2>/dev/null
    fi
    ;;
  go)
    if command -v gofmt &>/dev/null; then
      gofmt -w "$file" 2>/dev/null
    fi
    ;;
  rs)
    if command -v rustfmt &>/dev/null; then
      rustfmt "$file" 2>/dev/null
    fi
    ;;
  rb)
    if command -v rubocop &>/dev/null; then
      rubocop -a --fail-level error "$file" 2>/dev/null
    fi
    ;;
esac
