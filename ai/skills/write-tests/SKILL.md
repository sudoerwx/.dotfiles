---
name: write-tests
description: Identify gaps in behavioral coverage and add focused deterministic tests.
---

Map a user-visible contract to existing tests. Prioritize a missing case by likely impact, such as a boundary input, failed write, or repeated operation. Pick the lowest test layer that actually observes the behavior.

Use nearby fixtures and helpers. Control time, randomness, network, and temporary data. Assert returned results or visible side effects. Reserve call-count assertions for contractual effects such as exactly one notification.

Demonstrate that the assertion detects the intended failure when practical. Run the test alone, then with its suite to catch order dependence. Report the behavior protected, executed commands, and gaps requiring a different environment.
