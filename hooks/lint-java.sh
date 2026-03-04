#!/bin/bash
# PostToolUse hook: auto-lint Java files with Checkstyle after Edit/Write
# Runs ./gradlew checkstyleMain on the vaanee-api module (uses Gradle daemon for speed)

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

# Skip if no file path or not a Java file in vaanee-api/src/main
if [[ -z "$FILE_PATH" ]]; then
  exit 0
fi

if [[ "$FILE_PATH" == *.java ]] && [[ "$FILE_PATH" == */vaanee-api/src/main/* ]]; then
  cd "$CLAUDE_PROJECT_DIR/vaanee-api" 2>/dev/null || exit 0
  ./gradlew checkstyleMain -q --daemon 2>&1 | tail -20
fi

exit 0
