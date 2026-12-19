---
name: fix-bug
description: Reproduce a failure, isolate its cause, and verify a narrow regression fix.
---

Capture expected and observed behavior, the smallest failing input, and relevant versions. Reproduce in an isolated fixture. Record the original failure or explain what prevents reproduction.

Trace the failing value backward to the first violated invariant. Test a competing explanation by changing one variable. When practical, encode the failure as a regression test and confirm it fails for the expected reason before patching.

If two patches fail for the same reason, stop patching. Recheck the owning boundary and isolate the first wrong value before trying again.

Correct the cause at the owning boundary. Repeat the original reproduction, a neighboring valid case, and the affected suite. Report cause, evidence before and after, and residual uncertainty. Avoid masking failures with blanket retries or swallowed errors.
