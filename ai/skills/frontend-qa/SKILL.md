---
name: frontend-qa
description: Verify an interface change in a browser across interactions, viewports, and accessible states.
---

Read project launch and browser-test instructions. Identify the route, supported browsers, and expected journey. Use existing automation and disposable local data. Confirm the correct app and account before interacting.

Exercise the main path by keyboard and pointer at desktop and narrow widths. Check focus after navigation, labels, scrolling, clipping, and persistence after refresh. Cover relevant loading, empty, error, and recovery states. Inspect console errors and failing requests without recording sensitive payloads.

For each defect, provide steps, viewport, expected and actual behavior, and sanitized evidence. Recheck fixes in the same conditions. If browser access is unavailable, list the unexecuted checks explicitly.

Use the worktree's URL and wait for a visible application-specific readiness signal. Refresh the page snapshot after navigation or a major DOM change. Record the route, viewport, steps and observed state. Save sanitized screenshots only when needed, outside tracked files.
