---
name: dotfiles-verify-change
description: Verify a patch through focused checks and report reproducible evidence and coverage gaps.
---

1. Read the diff, acceptance criteria, and repository test instructions.
2. Select existing focused checks for normal behavior and plausible regressions. Use temporary data or mocks for services unless a live check is authorized.
3. Run the checks and record each command and its result. For failures, capture the smallest reproduction you can support.
4. Report remaining coverage gaps and distinguish observed failures from untested paths.
