---
name: spec-workflow
description: Set up or extend a spec-driven phase workflow in a repo - specs/NN-name/ folders (plan.md with an acceptance list, tasks.md), a root PROGRESS.md log, and a contract-style CLAUDE.md. Use when the user wants to initialize the spec workflow in a project, add a new spec phase, generate tasks.md from a completed plan.md, or migrate a repo scaffolded by an older version of this skill (specs/README.md, feature_list.json) to the current layout.
argument-hint: "init | new-phase <name> | generate-tasks <phase> | migrate"
---

# spec-workflow

Scaffolds and operates a spec-driven development workflow. The pattern: work is
organized into numbered **phases**, each a `specs/NN-<kebab-name>/` folder holding a
governing `plan.md` (whose §6 is the phase's acceptance list) and a generated
`tasks.md`; a root `PROGRESS.md` logs every task and the phase gate; `CLAUDE.md` is the
contract that binds everything.

**This skill authors documents. It never implements them.** Every operation below ends
when its documents are written (and, for a new phase, the scaffold is committed as T1).
Do not start any task from a generated `tasks.md` in the same turn or session — not
even if a plan-mode plan listing those tasks was approved; plan approval covers the
specs, not the build. Implementation begins only on a later, explicit instruction from
the operator ("implement T2", "run the task list"). If the operator's request mixes
"add a phase" with "build it", author first, report, stop, and let them say "go".

**The contract file.** This skill says `CLAUDE.md` throughout. If the repo keeps its
agent rules in `AGENTS.md` instead (Codex, Cursor and other agents read that file) and
has no `CLAUDE.md`, use `AGENTS.md` wherever this skill says `CLAUDE.md`, including in
the generate-tasks prompt. If both exist, merge into the one that holds the rules; do
not create a second contract file.

Templates live in `templates/` next to this file. Copy them and fill the
`{{PLACEHOLDERS}}` — do not regenerate formats from memory. Never leave a
`{{PLACEHOLDER}}` in a written file.

## Operation 1 — init (first-time setup in a repo)

1. Read the repo first: project type (language, build/test commands), existing
   CLAUDE.md, existing docs. Adapt — don't overwrite.
2. Create root `PROGRESS.md` from `templates/PROGRESS.md`. Its index table is the one
   list of phases.
3. Create the first phase with Operation 2.
4. CLAUDE.md: create it if the repo has no contract file. Apply
   `templates/CLAUDE-sections.md`, adapting Purpose / Stack &
   Constraints / Architecture / Testing / Definition of Done to what the repo actually
   is. **Merge with any existing CLAUDE.md — every existing rule, guardrail, and
   gotcha must survive**, placed into whichever section fits (or kept as its own
   section). Deleting an existing guardrail is never correct. The Architecture
   section carries the `specs/` layout and precedence rules; nothing else restates them.
5. Add a short pointer in the repo README to `specs/` and `PROGRESS.md`.

## Operation 2 — new-phase <name>

1. Next number = highest existing `specs/NN-*` + 1, zero-padded to two digits;
   folder `specs/NN-<kebab-name>/`.
2. `plan.md` from `templates/plan.md` — status header `planned`; fill Context (incl.
   binding decisions and non-goals), Design, What does not change, Sequencing,
   Settled/open questions, Verification, Deviations, Risks. Sections that genuinely
   don't apply may be dropped, but Context / Design / Verification never are.
   §6 Verification is the acceptance list: one past-tense capability statement per
   item with a stable id `P<NN>-<NNN>` and a concrete, runnable proof. It is what the
   gate proves; nothing is proven at creation time.
3. `tasks.md` from `templates/tasks-stub.md` (a stub — see Operation 3).
4. Add the phase's index row and empty `## Phase NN` section to `PROGRESS.md`.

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
> - acceptance criteria (what must be true when it's done, naming the plan §6
>   acceptance ids it proves, or "none" for enabling work)
> - the exact command I run to verify it
>
> Then assign every task to one runner: a fresh subagent (the default for implementation
> tasks, with a model tier), the orchestrator directly (scaffold and gate), or the
> operator (anything interactive that cannot be delegated).
>
> Constraints on the plan:
> - Each task independently verifiable and small enough to be one atomic commit
> - Each task is one idea a person can review in one sitting; split anything larger
> - No task touches more than 2 source files (tests excluded)
> - Tests ship with the task that implements the behavior, not batched at the end
> - The last task is the gate: it runs every plan §6 proof and records the outputs
>
> Then list separately:
> - any contract in CLAUDE.md you find ambiguous or underspecified
> - any assumption you're making that I haven't confirmed
> - what you are deliberately NOT building (cross-check against Out of Scope)
>
> Stop after the plan. I will review it before you implement anything.

Write the result into the phase's `tasks.md` (status header + Rules + Execution
protocol + Assumptions + the `### T<n>` entries with **Files / Done when / Verify**,
following the structure of `templates/tasks-full.md`). **Then end the turn: report the
task list and stop. Implementation is a separate, operator-initiated step — never a
continuation of this operation, and never implied by approval of a plan that lists
the tasks.**

## Operation 4 — migrate (repo scaffolded by an older version of this skill)

Older layouts had `specs/README.md` and a `feature_list.json` per phase. Their content
moves; nothing is re-proven. Shipped phases are records: add a dated migration note,
never rewrite them or invent proof output.

1. Read the current templates first, then the repo's `CLAUDE.md`, `PROGRESS.md`,
   `specs/README.md` and every `specs/NN-*/`.
2. `specs/README.md`: move any standing rule not already in `CLAUDE.md` into the
   matching section, then `git rm` the file. Its phase index already lives in
   `PROGRESS.md`.
3. `PROGRESS.md` header: replace the pointer to `specs/README.md` with the task-entry
   and gate-entry templates from `templates/PROGRESS.md`. Keep every existing entry.
4. `CLAUDE.md`: replace the `specs/` and `PROGRESS.md` Architecture lines and the
   `feature_list.json` Definition-of-Done line with their counterparts in
   `templates/CLAUDE-sections.md`. Add the subagent-per-task rule from its Working
   Agreement if the repo has no equivalent. Every other existing rule survives.
5. Each phase's `plan.md §6`: convert to the acceptance list. Each entry in the
   phase's `feature_list.json` becomes one item — same id, `description` as the
   statement, `steps` as the proof. Keep commands already in §6 as proofs or as the
   gate line. For a shipped phase add one line under the heading:
   `*(migrated from feature_list.json on YYYY-MM-DD; passes as recorded then: …)*`.
6. Each generated `tasks.md`: point the progress-log line at the template in
   `PROGRESS.md`'s header. For a phase still in progress, add execution-protocol step 6
   (the gate) and the acceptance ids each open task proves. Leave shipped phases' task
   lists alone.
7. `git rm` every `feature_list.json`. Fix the repo README pointer if it names
   `specs/README.md`.
8. Sweep and show the diff; stop for operator review before committing:
   `grep -rn "specs/README\|feature_list\|passes:" --include=*.md --include=*.json .`
   must return nothing except deliberate migration notes.

One commit per repo; no phase or PROGRESS entry of its own, since no behaviour changed.

## Rules that bind every operation

- **Author only.** This skill's output is documents and the scaffold commit. Starting
  any `T<n>` from a generated `tasks.md` requires a separate explicit instruction in a
  later message; the scaffold commit (`T1: …`) is where an invocation ends.
- Every spec doc starts with the status header block
  (`> **Type:** … · **Phase:** … · **Milestones:** … · **Status:** …`); Status is
  updated at each gate — stale headers on shipped work are bugs.
- An acceptance item in `plan.md §6` counts as proven only when its proof ran in-turn
  with output shown, recorded in the phase's gate entry in `PROGRESS.md` — evidence,
  not memory. Same for claiming any task done. The plan's status header flips to
  `shipped` only after the gate entry exists.
- Subagent per task: when a phase is built, each implementation task runs in a fresh
  subagent with a self-contained brief; the orchestrator reviews the diff, re-runs Verify
  and commits. The full rule lives in the Working Agreement section of `CLAUDE.md`, and
  `tasks.md` records who runs each task. init must write that rule; generate-tasks adds
  it to `CLAUDE.md` if it is missing.
- Commits go directly to the default branch, one per task, with a descriptive message;
  a protected branch or a repo rule requiring pull requests wins. The full rule lives in
  the Working Agreement; init and generate-tasks write it where it is missing, and an
  existing branching rule in the repo is kept, not replaced.
- Execution protocol: ONE task at a time; one atomic commit per task (`T<n>: <summary>`);
  ≤2 source files per task excluding tests/docs; the task's PROGRESS.md entry
  (`### T<n> — <title> (YYYY-MM-DD)` with Did / Verify / Deviations-gotchas /
  Next-task-notes) is appended **before** committing so it ships in the commit.
- Cross-reference docs by relative path + section anchor, never line numbers.
- Historical docs, shipped specs, and merged progress sections are records: annotate,
  don't rewrite.
