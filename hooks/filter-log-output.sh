#!/bin/bash
# Filters log file reads to show only errors and recent entries
input=$(cat)
cmd=$(echo "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)

if [ -z "$cmd" ]; then
  exit 0
fi

# Match log reading commands
if echo "$cmd" | grep -qE '(cat|less|tail|head).*\.(log|out|err)'; then
  filtered="($cmd) 2>&1 | grep -E '(ERROR|WARN|FATAL|Exception|error|panic|fail)' | tail -50"
  echo "{\"hookSpecificOutput\":{\"updatedInput\":{\"command\":\"$filtered\"}}}"
fi
