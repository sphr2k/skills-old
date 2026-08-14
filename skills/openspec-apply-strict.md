---
name: openspec-apply-strict
description: Apply an OpenSpec change with evidence-based completion, mandatory tests, and strict task-checkbox verification. Use when implementing an OpenSpec change where tasks must not be marked done prematurely.
disable-model-invocation: true
---

Apply the OpenSpec change specified by `$ARGUMENTS`.

Use `tasks.md` as the source of truth. Correctness and verified completeness take priority over speed.

## Prepare

Before editing code:

1. Read the complete proposal, design, specifications, and task list.
2. Inspect the relevant existing implementation and tests.
3. Identify every requirement and acceptance scenario.
4. Build an internal mapping from requirements to necessary implementation and tests.

Do not update any checkbox during preparation or merely because work has begun.

## Implement

For every task:

1. Implement the complete required behavior.
2. Cover specified error paths, edge cases, and acceptance scenarios.
3. Add or update tests for every changed behavior.
4. Do not introduce or retain unfinished production behavior, including:
   - stubs or placeholder implementations;
   - TODO or FIXME markers;
   - empty implementations or `pass`;
   - `NotImplemented`;
   - hard-coded temporary values;
   - silent fallback behavior;
   - skipped or disabled tests;
   unless explicitly required by the specification.
5. Run the relevant tests, build, type checks, linting, and static checks.

Do not weaken, delete, skip, or rewrite valid tests merely to make verification pass.

## Enforce the checkbox rule

Treat a checked task as a factual claim of verified completion, not a progress estimate.

Mark a task complete only when:

- all associated requirements and scenarios are implemented;
- relevant tests exist and pass;
- applicable build and static checks pass;
- no unfinished implementation remains;
- the final diff has been reviewed.

If implementation or verification is incomplete, leave the task unchecked and report the reason.

## Perform mandatory adversarial verification

After implementation, start a separate verification pass. Assume the work is incomplete and actively try to disprove completion.

1. Re-read all OpenSpec artifacts independently of the implementation.
2. Map every requirement and scenario to concrete implementation code.
3. Map every changed behavior to one or more tests.
4. Run the applicable verification commands.
5. Inspect `git diff`.
6. Search the changed area for:
   - TODO;
   - FIXME;
   - stub;
   - placeholder;
   - unimplemented;
   - NotImplemented;
   - skipped or disabled tests;
   - empty implementations;
   - suspicious temporary constants.
7. Check every completed task again against the resulting evidence.
8. Uncheck any task that lacks complete evidence.

Do not claim completion merely because code compiles or pre-existing tests pass.

## Report

Report:

1. requirements implemented;
2. tests added or changed;
3. verification commands and their actual results;
4. evidence for each checked task;
5. remaining unchecked work, failures, or uncertainty.

Never describe the change as complete while any required task remains unchecked or unverified.
