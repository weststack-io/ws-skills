# Project: {{NAME}}

## Purpose

{{One paragraph: what this does and who uses/operates it.}}

{{## The one rule — OPTIONAL: if the repo has a single non-negotiable guardrail
(a file that must never be deployed/run/deleted), give it its own section here,
directly after Purpose, so it cannot be missed.}}

## Stack & Constraints

- {{Language/runtime and versions}}
- {{External-service posture: what runs locally, what needs credentials}}
- {{Dependency policy: keep minimal, justify any addition}}
- {{Domain constraints the code can't express — naming legacies, gated decisions,
  external owners}}

## Architecture

- {{path}} — {{one-line role}}
- `specs/NN-<name>/` — one folder per phase, numbered in order. Fixed file names:
  `plan.md` (the governing spec; §6 is the acceptance list with stable `P<NN>-<NNN>`
  ids) and `tasks.md` (the execution breakdown, generated from the plan). Precedence
  within a phase: `plan.md` > `tasks.md`; this file binds both. Every spec doc starts with the status header
  `> **Type:** … · **Phase:** … · **Milestones:** … · **Status:** …`, updated at each gate
- `PROGRESS.md` — the phase index and per-task progress log (entry template in its header)

## Conventions

- {{Code-shape rules: purity, boundaries, naming, error handling}}
- {{What stays parameterized vs hard-coded}}
- {{What never appears in committed files (secrets, build artifacts, logs)}}

## Testing

- Run: {{exact command(s)}}
- {{Coverage expectations per unit of work}}
- A change isn't done until its Verify command ran in-turn with real output shown —
  evidence, not memory

## Definition of Done (per phase)

- {{The phase's objective gates — build green, end-to-end path proven}}
- Every acceptance item in `plan.md §6` has its proof output in the phase's gate entry
  in `PROGRESS.md`; the plan's status header says `shipped` only after that
- Each task's `PROGRESS.md` entry ships in the same commit as the task

## Working Agreement (for the agent)

- Implement ONE task from `specs/<phase>/tasks.md` at a time, in order, never in parallel.
  Stop and report after each, unless the operator asked for the whole phase; then
  continue to the next task once the current one is committed
- Show the diff summary before moving on
- **Subagent per task.** The main session orchestrates; it spawns a fresh-context
  subagent for each implementation task instead of implementing in its own context.
  - Brief: an instruction to read this file first, the task entry verbatim, the plan
    sections it cites, and gotchas from the previous tasks' `PROGRESS.md` entries. Never
    the whole conversation
  - Model: the cheapest tier that cannot hurt the result for mechanical or tightly
    specified tasks, the strongest for design-heavy or critical ones; when in doubt, go
    one tier up. A tier pinned in `tasks.md` wins
  - The subagent touches only its task's files and does not commit. The orchestrator
    reviews the diff, re-runs the task's Verify itself (a subagent's claim is not
    evidence), and makes the commit
  - The scaffold task and the gate run in the main session. Tasks that need the
    operator (sign-ins, live deploys, admin consoles) are never delegated
  - If the agent has no subagents, it implements each task directly under the same rules
- **Commits.** One atomic commit per task, made directly on the default branch (`main`); no
  feature branches. The tree builds and its tests pass at every commit. If the branch is
  protected or the repo requires pull requests, follow that instead. Commit locally; push
  only when the operator asks or this file says to
- **Commit messages.** Subject `T<n>: <what changed, specifically>`, so the log reads
  without opening the diff ("T4: reject invoices with a negative total", not "T4: update
  validation"). Add a body saying why, and anything surprising, unless it is obvious
- **Digestible chunks.** A task is one idea a person can review in one sitting. If it grows
  past that, or past 2 source files, stop and split it in `tasks.md` first
- If a requirement is ambiguous, ask instead of assuming
- Do not refactor unrelated code; historical docs are records — annotate, don't rewrite
- Append the task's `PROGRESS.md` entry before committing so it ships in the commit
{{- Repo-specific never-do lines}}
