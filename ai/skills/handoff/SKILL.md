---
name: handoff
description: Prepare a concise, evidence-based transfer to another agent or a later session.
---

Check the actual branch, recent changes and remaining work. Summarize the goal, decisions, changed paths, checks run with results, open risks and next action. Separate pre-existing edits. Exclude credentials, environment values and raw logs.

If the user requested persistence and the local .ai workspace exists, update task.md, plan.md, progress.md and verification.md there as relevant. Otherwise return the handoff in chat. Remind the next agent to confirm the checkout and diff before continuing.
