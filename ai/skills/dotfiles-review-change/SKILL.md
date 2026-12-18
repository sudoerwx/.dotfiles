---
name: dotfiles-review-change
description: Review a patch for behavioral regressions, compatibility, and missing verification.
---

1. Read the requirements and diff against the intended base. Follow changed code through its callers.
2. Look for regressions in supported inputs, existing data, failure recovery, and permissions.
3. For each actionable finding, give its severity, file and line, triggering condition, and effect.
4. If there are no findings, say so and name any verification still outstanding.
