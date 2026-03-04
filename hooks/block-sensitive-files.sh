#!/bin/bash
# PreToolUse hook: block edits to sensitive files (.env, credentials, secrets, .git)
# Outputs JSON denial for Claude Code to interpret

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

if [[ -z "$FILE_PATH" ]]; then
  exit 0
fi

BASENAME=$(basename "$FILE_PATH")
BLOCKED=false
REASON=""

# Block .env files
if [[ "$BASENAME" == .env || "$BASENAME" == .env.* ]]; then
  BLOCKED=true
  REASON="Editing .env files is blocked - use .env.example as template"
fi

# Block credentials/secrets files
if [[ "$BASENAME" == *credential* || "$BASENAME" == *secret* || "$BASENAME" == *private_key* ]]; then
  BLOCKED=true
  REASON="Editing credential/secret files is blocked for safety"
fi

# Block .git internals
if [[ "$FILE_PATH" == */.git/* ]]; then
  BLOCKED=true
  REASON="Editing .git internals is blocked"
fi

# Block lock files (should only change via package manager)
if [[ "$BASENAME" == "package-lock.json" || "$BASENAME" == "yarn.lock" || "$BASENAME" == "pnpm-lock.yaml" || "$BASENAME" == "gradle.lockfile" ]]; then
  BLOCKED=true
  REASON="Editing lock files directly is blocked - use the package manager"
fi

if [[ "$BLOCKED" == "true" ]]; then
  jq -n --arg reason "$REASON" '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: $reason
    }
  }'
fi

exit 0
