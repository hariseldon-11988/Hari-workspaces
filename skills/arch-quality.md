---
description: Run architectural quality assessment (coupling metrics, fitness functions, structural rules)
---

# Architectural Quality Assessment

Run the on-demand architecture quality suite for vaanee-api.

## Steps

1. Run the assessment:
```bash
cd vaanee-api && ./gradlew architectureQuality
```

2. Parse the output and summarize:
   - **Structural rules**: List which passed, which have suppressions, any new violations
   - **Coupling metrics**: Print the metrics table, highlight any package with D > 0.5
   - **Fitness functions**: List each FF result (pass/advisory/fail)

3. For any failures or warnings:
   - Identify the violating classes
   - Suggest whether to fix or suppress (with Jira ticket)
   - For coupling metrics, suggest refactoring candidates if D > 0.5

4. Summary format:
```
## Architecture Quality Report

### Structural Rules: X/10 passing (Y suppressed violations)
- [list any failures]

### Coupling Metrics
[paste metrics table]
- Packages in Zone of Pain: [list]
- Packages in Zone of Uselessness: [list]

### Fitness Functions: X/4 passing
- FF1 (Strategy Extensibility): PASS/FAIL
- FF2 (Service Isolation): PASS/ADVISORY
- FF3 (Max Fan-out): PASS/FAIL (N suppressed)
- FF4 (Clean Controllers): PASS/FAIL

### Recommended Actions
- [actionable next steps]
```
