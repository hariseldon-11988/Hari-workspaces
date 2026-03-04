#!/bin/bash
# PostToolUse hook: validate memory file standards after Edit/Write
# Enforces: timestamps, MEMORY.md line limit, no completed features in MEMORY.md,
# decisions.md structure, session-log.md format
#
# Memory dir is user-scoped (outside project repo):
MEMORY_DIR="$HOME/.claude/projects/-Users-pratyushrai-projects-Vaanee-code-vaanee/memory"

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

# Skip if no file path or not a memory file
if [[ -z "$FILE_PATH" ]]; then
  exit 0
fi

if [[ "$FILE_PATH" != */memory/*.md ]]; then
  exit 0
fi

BASENAME=$(basename "$FILE_PATH")
WARNINGS=""

# --- Rule 1: MEMORY.md line count ≤150 ---
if [[ "$BASENAME" == "MEMORY.md" ]]; then
  LINE_COUNT=$(wc -l < "$FILE_PATH" 2>/dev/null | tr -d ' ')
  if [[ "$LINE_COUNT" -gt 150 ]]; then
    WARNINGS="${WARNINGS}[MEMORY VIOLATION] MEMORY.md is ${LINE_COUNT} lines (limit: 150). Move content to topic files.\n"
  fi

  # --- Rule 2: No completed feature details in MEMORY.md ---
  # Check for multi-line feature blocks (commits, subtask counts, etc.)
  if grep -qE '(FULLY COMPLETE|ALL DONE)' "$FILE_PATH" 2>/dev/null; then
    MATCH=$(grep -n -E '(FULLY COMPLETE|ALL DONE)' "$FILE_PATH" | head -3)
    WARNINGS="${WARNINGS}[MEMORY VIOLATION] MEMORY.md contains completed feature details that should be in completed-features.md:\n${MATCH}\n"
  fi
fi

# --- Rule 3: Timestamp validation (all files except session-log.md) ---
if [[ "$BASENAME" != "session-log.md" && "$BASENAME" != "MEMORY.md" ]]; then
  # Check for sections (## or ###) without any date pattern nearby
  SECTIONS_WITHOUT_DATES=0
  TOTAL_SECTIONS=0

  while IFS= read -r line_num; do
    TOTAL_SECTIONS=$((TOTAL_SECTIONS + 1))
    # Check next 3 lines after the heading for a date pattern
    HAS_DATE=$(sed -n "$((line_num)),$(( line_num + 3 ))p" "$FILE_PATH" | grep -cE '[0-9]{4}-[0-9]{2}-[0-9]{2}|Session [0-9]+')
    if [[ "$HAS_DATE" -eq 0 ]]; then
      SECTIONS_WITHOUT_DATES=$((SECTIONS_WITHOUT_DATES + 1))
    fi
  done < <(grep -n '^### ' "$FILE_PATH" 2>/dev/null | cut -d: -f1)

  if [[ "$SECTIONS_WITHOUT_DATES" -gt 0 && "$TOTAL_SECTIONS" -gt 0 ]]; then
    WARNINGS="${WARNINGS}[MEMORY VIOLATION] ${BASENAME} has ${SECTIONS_WITHOUT_DATES}/${TOTAL_SECTIONS} sections without timestamps. Add 'Created: YYYY-MM-DD | Last verified: YYYY-MM-DD'.\n"
  fi
fi

# --- Rule 4: decisions.md structure validation ---
if [[ "$BASENAME" == "decisions.md" ]]; then
  # Check that decision entries have the required fields
  DECISIONS=$(grep -c '^### D[0-9]' "$FILE_PATH" 2>/dev/null)
  DECISIONS=${DECISIONS:-0}
  HAS_WHY=$(grep -c '^\- \*\*Why\*\*' "$FILE_PATH" 2>/dev/null)
  HAS_WHY=${HAS_WHY:-0}
  if [[ "$DECISIONS" -gt 0 && "$HAS_WHY" -lt "$DECISIONS" ]]; then
    WARNINGS="${WARNINGS}[MEMORY VIOLATION] decisions.md has ${DECISIONS} decisions but only ${HAS_WHY} have **Why** fields. Every decision needs: Options, Chose, Why, Trade-off, Revisit if.\n"
  fi
fi

# --- Rule 5: session-log.md must be append-only (check it ends with most recent) ---
if [[ "$BASENAME" == "session-log.md" ]]; then
  # Verify table format exists
  if ! grep -q '| Session' "$FILE_PATH" 2>/dev/null; then
    WARNINGS="${WARNINGS}[MEMORY VIOLATION] session-log.md must have a table with columns: Session, Date, Key Outcomes.\n"
  fi
fi

# --- Rule 6: mistakes.md structure ---
if [[ "$BASENAME" == "mistakes.md" ]]; then
  # Check that entries have the required structure
  ENTRIES=$(grep -c '^### M[0-9]' "$FILE_PATH" 2>/dev/null)
  ENTRIES=${ENTRIES:-0}
  HAS_PREVENTION=$(grep -c '^\- \*\*Prevention\*\*' "$FILE_PATH" 2>/dev/null)
  HAS_PREVENTION=${HAS_PREVENTION:-0}
  if [[ "$ENTRIES" -gt 0 && "$HAS_PREVENTION" -lt "$ENTRIES" ]]; then
    WARNINGS="${WARNINGS}[MEMORY VIOLATION] mistakes.md has ${ENTRIES} entries but only ${HAS_PREVENTION} have **Prevention** rules. Every mistake needs: What, Root cause, Fix, Prevention.\n"
  fi
fi

# Output warnings if any
if [[ -n "$WARNINGS" ]]; then
  echo -e "$WARNINGS"
fi

exit 0
