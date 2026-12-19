---
name: review-code
description: Independently review working changes or a branch for actionable defects and regressions.
---

Establish the intended base and contract. Inspect status, staged and unstaged changes, and relevant new files. For a branch, compare from the merge base. Record any inaccessible scope. Form your own expectations from requirements and callers before reading the author's explanation.

For comparisons, evaluate inputs below, exactly at and above each boundary. For defaulting or validation, distinguish absent, empty and valid falsy values. For each changed assumption, trace a concrete input through the old and new paths. Check compatibility, permissions, failure recovery, concurrency, and tests where applicable. Discard hypotheses contradicted by surrounding code. Stay read-only.

Order findings by impact. Cite changed file and line, trigger, observable consequence, and a focused check. Separate questions from findings. If none survive, say so and report coverage gaps.
