# Implementation Task List — {{M#}} ({{PHASE_TITLE}})

> **Type:** tasks · **Phase:** {{NN}} {{Phase Name}} · **Milestones:** {{M#}} · **Status:** planned

Derived from `plan.md` (which governs on conflict). `CLAUDE.md` rules bind both.
Supersessions are listed in `plan.md §7`.

**Rules:** one atomic commit per task, ≤2 source files per task excluding tests and the
progress log; tests ship in the same commit as the behavior they cover; tasks are
dependency-ordered; the phase ends with the Definition of Done satisfied.

## Execution protocol

1. One task at a time; do not start T<n+1> until T<n> is committed.
2. {{Delegation model, if any: which tasks run in fresh subagents (self-contained
   briefs: the task entry verbatim + the plan sections it cites + gotchas from the
   previous task's PROGRESS entry), which the orchestrator runs directly, which are
   operator-run/interactive and cannot be delegated.}}
3. Run the task's Verify command in the same turn as the claim.
4. Append the task's PROGRESS.md entry before committing so it ships in the commit.
5. Commit message `T<n>: <summary>`; the gate commit is `{{M#}}: <summary>`.
6. The last task is the gate: run every acceptance proof from `plan.md §6`, record each
   id with its real output in the phase's gate entry in PROGRESS.md, and flip the status
   headers of `plan.md` and this file to `shipped <date>`.

## Progress log

Entries go to root `PROGRESS.md` under `## Phase {{NN}} — {{Phase Name}} ({{M#}})`
using the `### T<n> — <title> (YYYY-MM-DD)` template in that file's header.

## Assumptions

1. {{Preconditions this task list takes as given — verified, with pointers.}}

---

### T1 — {{title}}

- **Files:** {{files this task touches}}
- **Done when:** {{acceptance criteria — what must be true, citing plan.md sections and
  the `P{{NN}}-NNN` acceptance ids this task proves, or "none (enabling work)"}}
- **Verify:** {{the exact command(s), runnable as written}}

### T2 — {{title}} _(depends: T1)_

- **Files:** …
- **Done when:** …
- **Verify:** …
