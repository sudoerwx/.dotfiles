---
name: aws-development
description: Implement repository-specific SST and AWS Lambda changes using existing stage, resource, and event conventions.
---

Identify the SST major version from manifests and lockfiles. Read the app config, neighboring infrastructure definitions, resource bindings, handler examples, and CI stage selection. Follow the installed version's patterns for links, environment values, and generated types.

Trace one event from its source through validation, authorization, side effects, and response. Match runtime, packaging, timeout, and logging conventions. For queues and retries, account for duplicate deliveries, partial failures, and idempotency. Scope resource permissions to required actions and resources.

Use local fixtures for success, invalid input, and retry behavior. Run existing offline checks. Treat SST dev, deploy, removal, and cloud-backed previews as potentially mutating. Obtain explicit approval for the account, region, stage, and operation first. Report infrastructure changes, rollback implications, and unverified cloud behavior.

For worktree runs, verify the active database and SST stage against the project's naming rules. Confirm stage isolation before invoking a cloud-backed tool. Use a mock event when shared infrastructure is the only available target.
