#!/bin/bash
# PreToolUse hook: block malformed writes to memory files BEFORE they happen
# Enforces: MEMORY.md line limit, no completed-feature markers, session-log append-only
#
# Memory dir is user-scoped (outside project repo):
MEMORY_DIR="$HOME/.claude/projects/-Users-pratyushrai-projects-Vaanee-code-vaanee/memory"

INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // empty')
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

# Skip if no file path or not a memory file
if [[ -z "$FILE_PATH" ]]; then
  exit 0
fi

if [[ "$FILE_PATH" != */memory/*.md ]]; then
  exit 0
fi

BASENAME=$(basename "$FILE_PATH")

deny() {
  jq -n --arg reason "$1" '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: $reason
    }
  }'
  exit 0
}

# --- Rule 1: Write to MEMORY.md must not exceed 150 lines ---
if [[ "$BASENAME" == "MEMORY.md" && "$TOOL_NAME" == "Write" ]]; then
  CONTENT=$(echo "$INPUT" | jq -r '.tool_input.content // empty')
  if [[ -n "$CONTENT" ]]; then
    LINE_COUNT=$(echo "$CONTENT" | wc -l | tr -d ' ')
    if [[ "$LINE_COUNT" -gt 150 ]]; then
      deny "MEMORY.md would be ${LINE_COUNT} lines (limit: 150). Move content to topic files (completed-features.md, architecture-notes.md, etc.) before writing."
    fi
  fi
fi

# --- Rule 2: No completed-feature markers in MEMORY.md (Write or Edit) ---
if [[ "$BASENAME" == "MEMORY.md" ]]; then
  if [[ "$TOOL_NAME" == "Write" ]]; then
    CONTENT=$(echo "$INPUT" | jq -r '.tool_input.content // empty')
    if echo "$CONTENT" | grep -qiE '(FULLY COMPLETE|ALL DONE)'; then
      deny "MEMORY.md must not contain 'FULLY COMPLETE' or 'ALL DONE'. Move completed feature details to completed-features.md."
    fi
  elif [[ "$TOOL_NAME" == "Edit" ]]; then
    NEW_STRING=$(echo "$INPUT" | jq -r '.tool_input.new_string // empty')
    if echo "$NEW_STRING" | grep -qiE '(FULLY COMPLETE|ALL DONE)'; then
      deny "MEMORY.md must not contain 'FULLY COMPLETE' or 'ALL DONE'. Move completed feature details to completed-features.md."
    fi
  fi
fi

# --- Rule 3: session-log.md is append-only — block edits that replace existing rows ---
if [[ "$BASENAME" == "session-log.md" && "$TOOL_NAME" == "Edit" ]]; then
  OLD_STRING=$(echo "$INPUT" | jq -r '.tool_input.old_string // empty')
  # Block if old_string matches a table row (starts with |, contains Session number)
  if echo "$OLD_STRING" | grep -qE '^\| *[0-9]+'; then
    deny "session-log.md is append-only. You cannot edit or delete existing log rows. Only append new rows at the end."
  fi
fi

exit 0
