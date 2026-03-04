---
description: Run session-end checklist — verify handoff, log, mistakes, decisions, and memory hygiene
---

# Session-End Checklist

You are running the session-end verification checklist. Follow every step below carefully, report status for each, and prompt the user for any missing items.

## Memory Directory

All memory files live in: `$HOME/.claude/projects/-Users-pratyushrai-projects-Vaanee-code-vaanee/memory/`

## Steps

### 1. Read Current State

Read ALL of these memory files:
- `memory/session-handoff.md`
- `memory/session-log.md`
- `memory/mistakes.md`
- `memory/decisions.md`
- `memory/MEMORY.md`
- `memory/completed-features.md`

### 2. Check session-handoff.md

- Verify the "Last Updated" or header date matches today's date
- If it does NOT match today, ask: "session-handoff.md hasn't been updated this session. What should the handoff state say for the next session?"
- If it does match, report: "session-handoff.md is current."

### 3. Check session-log.md

- Look at the last row in the session log table
- Determine the current session number (last row's number + 1, or match MEMORY.md header)
- If the last row does NOT match today's date or the current session, ask: "session-log.md needs a new row. What were the key outcomes this session?"
- If it's current, report: "session-log.md is current."

### 4. Review for Unlogged Mistakes

Think about what happened in this conversation:
- Were there any failed attempts, retries, or errors?
- Did any tool calls fail?
- Were any wrong assumptions made?
- Did any tests fail unexpectedly?

If yes, ask: "I noticed [describe the issue]. Should this be added to mistakes.md?"
If no issues found, report: "No unlogged mistakes detected."

### 5. Review for Unlogged Decisions

Think about what happened in this conversation:
- Were any architecture, design, or product decisions made?
- Were any technology choices or tradeoff discussions resolved?
- Were any process changes agreed upon?

If yes, ask: "I noticed a decision was made about [topic]. Should this be added to decisions.md?"
If no decisions found, report: "No unlogged decisions detected."

### 6. Check for Completed Features

- Scan MEMORY.md for any references to features marked as complete, done, or shipped
- If found, ask: "MEMORY.md references [feature] as complete. Should it be moved to completed-features.md to free up line budget?"
- If none found, report: "No completed features need archiving."

### 7. MEMORY.md Line Count

- Run `wc -l` on MEMORY.md
- If over 150 lines: "MEMORY.md is [N] lines (limit: 150). Identify content to move to topic files."
- If at or under 150: "MEMORY.md is [N]/150 lines — within budget."

### 8. Staleness Sweep Check

- Read the session number from MEMORY.md header (e.g., "Session 100")
- If the session number is a multiple of 5, remind: "This is session [N] — staleness sweep is due. Check `Last verified` dates on all topic files. Entries >2 weeks old should be re-verified against code."
- If not a multiple of 5, report: "Next staleness sweep due at session [next multiple of 5]."

### 9. Output Summary

Present a final checklist summary:

```
## Session-End Summary

| Check | Status |
|-------|--------|
| session-handoff.md | ✅ Current / ⚠️ Needs update |
| session-log.md | ✅ Current / ⚠️ Needs new row |
| Unlogged mistakes | ✅ None / ⚠️ [count] to review |
| Unlogged decisions | ✅ None / ⚠️ [count] to review |
| Completed features | ✅ Clean / ⚠️ [count] to archive |
| MEMORY.md lines | ✅ [N]/150 / ⚠️ Over limit |
| Staleness sweep | ✅ Not due / ⚠️ Due now |
```

If ALL items are ✅, say: "All session-end checks passed. Safe to end session."
If any items are ⚠️, say: "Please address the items above before ending the session."
