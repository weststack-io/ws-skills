# spec-workflow

Set up and run a spec-driven phase workflow in any repository.

Skill source: [`skills/spec-workflow/SKILL.md`](../skills/spec-workflow/SKILL.md).

## What it does

Work is organised into numbered **phases**. Each phase is a folder `specs/NN-<kebab-name>/` holding:

| File | Role |
|---|---|
| `plan.md` | The governing spec for the phase: context, binding decisions, design, what does not change, sequencing, verification, risks. |
| `tasks.md` | The execution breakdown, generated from `plan.md`: dependency-ordered tasks, each with the files it touches, done-when criteria and the exact verify command. |
| `feature_list.json` | Structured tracker of what the phase delivers. Every feature starts at `passes: false`. |

Two files sit at the repo root:

- `specs/README.md` is the layout contract: naming, the status header every doc starts with, the
  `feature_list.json` schema and the per-task progress entry template.
- `PROGRESS.md` is the single ordered log for the whole project: one `## Phase NN` section per phase, one
  entry per task.

`CLAUDE.md` binds everything. The skill adds a contract-style set of sections (Purpose, Stack and
Constraints, Architecture, Conventions, Testing, Definition of Done, Working Agreement) by merging them into
whatever `CLAUDE.md` the repo already has.

The skill has three operations:

1. **init**: first-time setup. Reads the repo (language, build and test commands, existing `CLAUDE.md` and
   docs), creates `specs/README.md` and `PROGRESS.md`, creates the first phase, merges the `CLAUDE.md`
   sections, and adds a pointer to the workflow in the repo README.
2. **new-phase `<name>`**: creates the next numbered phase folder with `plan.md` (status `planned`),
   `feature_list.json` (all `passes: false`) and a `tasks.md` stub, and registers the phase in
   `PROGRESS.md` and `specs/README.md`.
3. **generate-tasks**: runs a fixed, review-gated prompt against a completed `plan.md` and writes the result
   into `tasks.md`. It stops for your review before anything is implemented.

All output is produced from the templates in `skills/spec-workflow/templates/`, so every repo that uses the
skill gets the same shapes.

## When to reach for it

- You are starting a project, or bringing an existing one under a written plan, and want the agent to work
  from specs instead of chat history.
- You are about to start a new chunk of work and want it planned as a phase with its own plan, tasks and
  progress log.
- You have finished a `plan.md` and want it turned into small, independently verifiable tasks before any
  code is written.
- You want a `CLAUDE.md` that reads like a contract: what the project is, what the agent may and may not do,
  and what "done" means.

Say what you want in plain words ("set up the spec workflow here", "add a new spec phase called billing",
"generate tasks for phase 02"). The skill is model-invoked, so the agent picks it up. In Claude Code you can
also type `/spec-workflow`.

## Common questions

**Will it overwrite my `CLAUDE.md`?**
No. `init` merges the template sections into the existing file. Every existing rule, guardrail and gotcha
survives, either under the matching section or as its own section. Deleting an existing rule is treated as a
bug.

**Can I skip sections of `plan.md`?**
Sections that genuinely do not apply may be dropped, but Context, Design and Verification never are.

**Why does every feature start at `passes: false`?**
`passes: true` means verified in the current turn with output shown. Evidence, not memory. The same rule
applies to claiming any task done.

**Why is task generation a separate step?**
So you can review the breakdown before the agent implements anything. The generated list ends with the
things the agent found ambiguous, the assumptions it made, and what it is deliberately not building.

**What are the rules during implementation?**
One task at a time. One atomic commit per task, named `T<n>: <summary>`. At most two source files per task,
tests excluded. Tests ship with the task they cover. The task's `PROGRESS.md` entry is appended before the
commit so it ships in the same commit.

**Where do the templates live?**
In `templates/` next to `SKILL.md`. The skill copies them and fills the `{{PLACEHOLDERS}}`. It never
regenerates the formats from memory, and it never leaves a placeholder in a written file.

## It's working if

After **init**:

- `specs/README.md` and a root `PROGRESS.md` exist.
- `specs/01-<name>/` contains `plan.md`, `feature_list.json` and `tasks.md`.
- Each of those docs starts with the status header line
  (`> **Type:** ... · **Phase:** ... · **Milestones:** ... · **Status:** planned`).
- `feature_list.json` parses, `total_features` equals the number of features, and every `passes` is `false`.
- `CLAUDE.md` now has the contract sections and still contains every rule it had before.
- No written file contains a leftover `{{PLACEHOLDER}}`.

After **generate-tasks**:

- `tasks.md` has a numbered `### T<n>` list, each with Files, Done when and Verify.
- The agent has stopped and asked you to review before implementing.
