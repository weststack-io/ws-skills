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

- Implement ONE task from `specs/<phase>/tasks.md` at a time; stop and report
- Show the diff summary before moving on
- If a requirement is ambiguous, ask instead of assuming
- Do not refactor unrelated code; historical docs are records — annotate, don't rewrite
- Append the task's `PROGRESS.md` entry before committing so it ships in the commit
{{- Repo-specific never-do lines}}
