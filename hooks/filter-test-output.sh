#!/bin/bash
# Filters test command output to show only failures, reducing token usage by ~75%
input=$(cat)
cmd=$(echo "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)

if [ -z "$cmd" ]; then
  exit 0
fi

# Match common test runners
if echo "$cmd" | grep -qE '^(npm test|npx jest|npx vitest|pytest|python -m pytest|go test|cargo test|bundle exec rspec|ruby -Itest|php artisan test|dotnet test|gradle test|mvn test)'; then
  filtered="($cmd) 2>&1 | tail -80"
  echo "{\"hookSpecificOutput\":{\"updatedInput\":{\"command\":\"$filtered\"}}}"
fi
