---
name: implement-feature
description: Deliver a new user-visible capability from acceptance criteria through integration and verification.
---

Start with a concrete example of who does what and what they should observe. Identify an error case and behavior existing users rely on. Clarify decisions that would change the public contract.

Trace one comparable feature from its entry point through state, storage, and tests. Reuse its validation and error handling. For a cross-cutting change, map each criterion to a file and check before editing.

Apply the smallest end-to-end change. For a collection transformation, trace invalid items, normalization, order and duplicates through each step. Check observable results and the original input. Account for old data, retries, and intermediate UI states where relevant. Exercise the real entry point and run focused tests before broader repository checks. Report each criterion with evidence, remaining gaps, and any rollout steps.
