---
description: Run session-start checklist — load context, check state, confirm focus
---

# Session-Start Checklist

You are running the session-start context loading checklist. Follow every step below carefully, report status for each, and present a context brief to the user.

## Memory Directory

All memory files live in: `$HOME/.claude/projects/-Users-pratyushrai-projects-Vaanee-code-vaanee/memory/`

## Steps

### 1. Load Session State

Read these memory files (use parallel reads):
- `memory/session-handoff.md`
- `memory/session-log.md` (last 15 lines only)
- `memory/MEMORY.md`

### 2. Determine Session Number

- Read the session number from `MEMORY.md` header (e.g., "Session 104")
- The new session number is that number + 1
- Report: "Starting session [N]."

### 3. Check Session Handoff Freshness

- Check the date on `session-handoff.md`
- If it matches today: "Handoff was written earlier today — may reflect a prior session today."
- If it matches yesterday or recent: "Handoff is from [date] — context should be current."
- If it's older than 3 days: "Handoff is from [date] — context may be stale. Verify before relying on specific details."

### 4. Check for Uncommitted Work

- Run `git status` (short form)
- Run `git diff --stat` (staged + unstaged summary)
- If there are uncommitted changes, report: "Uncommitted changes detected: [summary]. These may be in-progress work from last session."
- If clean, report: "Working tree is clean."

### 5. Check Staleness Sweep

- If the new session number is a multiple of 5, flag: "Staleness sweep is due this session. Schedule it before session end."
- Otherwise: "Next staleness sweep due at session [next multiple of 5]."

### 6. Check Active Jira Work (Optional)

- Search Jira for issues assigned to current user with status "In Progress" in project VAN
- If found, list them briefly
- If Jira MCP is unavailable, report: "Jira check skipped — MCP unavailable." and move on

### 7. Present Context Brief

Synthesize the information into a concise brief:

```
## Session [N] — Context Brief

**Last session ([N-1])**: [1-2 sentence summary from session-log.md]

**Current state**:
- [Key active initiative and its phase]
- [Any uncommitted work]
- [Any in-progress Jira tickets]

**Handoff notes**: [Key next-steps from session-handoff.md]

**Flags**:
- [Staleness sweep due/not due]
- [Any stale handoff warning]
```

### 8. Confirm Focus

After presenting the brief, ask the user:

"What would you like to focus on this session?"

Provide options based on the handoff's "next steps" or "immediate resume" section, plus an open-ended option. Use the AskUserQuestion tool.

### 9. Update Session Number

After the user confirms focus, update the MEMORY.md header to reflect the new session number:
- Change `Last updated: YYYY-MM-DD (Session N-1)` to `Last updated: [today] (Session N)`
