---
name: spec-workflow
description: Set up or extend a spec-driven phase workflow in a repo - specs/NN-<name>/ folders (plan.md, tasks.md, feature_list.json), a root PROGRESS.md log, and a contract-style CLAUDE.md. Use when the user wants to initialize the spec workflow in a project, add a new spec phase, or generate tasks.md from a completed plan.md.
---

# spec-workflow

Scaffolds and operates a spec-driven development workflow. The pattern: work is
organized into numbered **phases**, each a `specs/NN-<kebab-name>/` folder holding a
governing `plan.md`, a generated `tasks.md`, and a `feature_list.json` tracker; a root
`PROGRESS.md` logs every task; `CLAUDE.md` is the contract that binds everything.

Templates live in `templates/` next to this file. Copy them and fill the
`{{PLACEHOLDERS}}` — do not regenerate formats from memory. Never leave a
`{{PLACEHOLDER}}` in a written file.

## Operation 1 — init (first-time setup in a repo)

1. Read the repo first: project type (language, build/test commands), existing
   CLAUDE.md, existing docs. Adapt — don't overwrite.
2. Create `specs/README.md` from `templates/specs-README.md` (fill the layout listing
   as phases are added).
3. Create root `PROGRESS.md` from `templates/PROGRESS.md`.
4. Create the first phase with Operation 2.
5. CLAUDE.md: apply `templates/CLAUDE-sections.md`, adapting Purpose / Stack &
   Constraints / Architecture / Testing / Definition of Done to what the repo actually
   is. **Merge with any existing CLAUDE.md — every existing rule, guardrail, and
   gotcha must survive**, placed into whichever section fits (or kept as its own
   section). Deleting an existing guardrail is never correct.
6. Add a short pointer in the repo README to `specs/README.md` and `PROGRESS.md`.

## Operation 2 — new-phase <name>

1. Next number = highest existing `specs/NN-*` + 1, zero-padded to two digits;
   folder `specs/NN-<kebab-name>/`.
2. `plan.md` from `templates/plan.md` — status header `planned`; fill Context (incl.
   binding decisions and non-goals), Design, What does not change, Sequencing,
   Settled/open questions, Verification, Deviations, Risks. Sections that genuinely
   don't apply may be dropped, but Context / Design / Verification never are.
3. `feature_list.json` from `templates/feature_list.json` — ids `P<NN>-<NNN>`, one
   past-tense capability statement per feature with concrete verify `steps`; **all
   `passes: false`** until verified in-turn; `total_features` == `features.length`.
4. `tasks.md` from `templates/tasks-stub.md` (a stub — see Operation 3).
5. Add the phase's index row and empty `## Phase NN` section to `PROGRESS.md`, and its
   row to the `specs/README.md` layout listing.

## Operation 3 — generate-tasks (from a completed plan.md)

Run this prompt against the phase (adapt file paths; keep the constraints verbatim):

> Read CLAUDE.md and specs/<phase>/plan.md fully. Do not write any code.
>
> Produce an implementation plan, tasks.md as a numbered task list, ordered by
> dependency, that ends with the Definition of Done satisfied.
>
> For each task:
> - one-line description
> - files it touches
> - acceptance criteria (what must be true when it's done)
> - the exact command I run to verify it
>
> Constraints on the plan:
> - Each task independently verifiable and small enough to be one atomic commit
> - No task touches more than 2 source files (tests excluded)
> - Tests ship with the task that implements the behavior, not batched at the end
>
> Then list separately:
> - any contract in CLAUDE.md you find ambiguous or underspecified
> - any assumption you're making that I haven't confirmed
> - what you are deliberately NOT building (cross-check against Out of Scope)
>
> Stop after the plan. I will review it before you implement anything.

Write the result into the phase's `tasks.md` (status header + Rules + Execution
protocol + Assumptions + the `### T<n>` entries with **Files / Done when / Verify**,
per the template's shipped-phase example structure). **Stop for operator review before
implementing anything.**

## Rules that bind every operation

- Every spec doc starts with the status header block
  (`> **Type:** … · **Phase:** … · **Milestones:** … · **Status:** …`); Status is
  updated at each gate — stale headers on shipped work are bugs.
- `passes: true` in feature_list.json means *verified in-turn with output shown* —
  evidence, not memory. Same for claiming any task done.
- Execution protocol: ONE task at a time; one atomic commit per task (`T<n>: <summary>`);
  ≤2 source files per task excluding tests/docs; the task's PROGRESS.md entry
  (`### T<n> — <title> (YYYY-MM-DD)` with Did / Verify / Deviations-gotchas /
  Next-task-notes) is appended **before** committing so it ships in the commit.
- Cross-reference docs by relative path + section anchor, never line numbers.
- Historical docs, shipped specs, and merged progress sections are records: annotate,
  don't rewrite.
