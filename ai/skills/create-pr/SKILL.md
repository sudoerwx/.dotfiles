---
name: create-pr
description: Prepare a pull request title, description, and verification evidence for a reviewed branch.
---

Confirm the target repository and base branch. Inspect commits and the merge-base diff. Flag uncommitted edits separately so the description matches what reviewers will receive. Check the repository's PR template and contribution rules.

Draft a short outcome-focused title. Explain the problem, observable change, implementation tradeoffs, and relevant rollout or reversal steps. Include actual checks and results, skipped checks with reasons, and sanitized UI evidence when useful. Link issues only when known.

Return the draft unless publishing is explicitly authorized. Before publication check for an existing PR for the same head and base. Avoid duplicate requests. Confirm the resulting URL and target branch.
