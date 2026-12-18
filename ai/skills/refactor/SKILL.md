---
name: refactor
description: Restructure implementation while preserving observable behavior and public contracts.
---

Name the maintenance problem and the boundary to simplify. Inventory callers, return values, errors, ordering, side effects, and relevant performance constraints. Capture existing behavior with focused examples or characterization tests.

Change one seam at a time. Keep renames separate from logic movement where feasible. Run the same checks after each step and compare outputs on representative and edge inputs. Stop and surface any behavior change requiring a product decision.

Review the final diff for accidental API, dependency, formatting, and data changes. Explain which responsibility moved, what became simpler, and how equivalence was checked.
