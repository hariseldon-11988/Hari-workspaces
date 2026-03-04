#!/bin/bash
# PostToolUse hook: auto-lint TypeScript files with ESLint after Edit/Write
# Reads JSON from stdin, extracts file_path, runs eslint on .ts/.tsx files in vaanee-web or vaanee-admin

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

# Skip if no file path or not a TS/TSX file
if [[ -z "$FILE_PATH" ]]; then
  exit 0
fi

if [[ "$FILE_PATH" == *.ts || "$FILE_PATH" == *.tsx ]]; then
  # Determine which project the file belongs to
  PROJECT_DIR=""
  REL_PATH=""

  if [[ "$FILE_PATH" == */vaanee-web/* ]]; then
    PROJECT_DIR="$CLAUDE_PROJECT_DIR/vaanee-web"
    REL_PATH="${FILE_PATH#*/vaanee-web/}"
  elif [[ "$FILE_PATH" == */vaanee-admin/* ]]; then
    PROJECT_DIR="$CLAUDE_PROJECT_DIR/vaanee-admin"
    REL_PATH="${FILE_PATH#*/vaanee-admin/}"
  fi

  # Skip if not in a known project
  if [[ -z "$PROJECT_DIR" ]]; then
    exit 0
  fi

  cd "$PROJECT_DIR" 2>/dev/null || exit 0

  # Skip node_modules and generated files
  if [[ "$REL_PATH" == node_modules/* ]] || [[ "$REL_PATH" == .next/* ]]; then
    exit 0
  fi

  npx eslint "$REL_PATH" --no-error-on-unmatched-pattern --format compact 2>&1 | head -20
fi

exit 0
