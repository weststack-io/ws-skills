# spec-workflow

Set up and run a spec-driven phase workflow in any repository.

Skill source: [`skills/spec-workflow/SKILL.md`](../skills/spec-workflow/SKILL.md).

## Purpose

spec-workflow gives a project a formal, repeatable structure for its software architecture, so that the
design can grow with the application. It is meant for building an application out incrementally, a feature or
a group of related features at a time, instead of designing everything up front or letting the architecture
emerge from a series of chat sessions.

Each increment is a phase, and each phase goes through the same loop:

1. **Decide.** Write down the design, the decisions behind it, what is out of scope and what must not change.
2. **Break down.** Turn the plan into small tasks, each with its own check, and review them before any code
   is written.
3. **Build.** Implement one task at a time and log what happened.
4. **Prove.** Close the phase by running the proof for every item on its acceptance list.

The next phase then starts from a written, proven base. Over time the `specs/` folders become the record of
how the architecture got to where it is and why, which a new teammate or a fresh agent session can read
instead of reconstructing it from the code.

The skill itself only writes the documents. Building starts when you tell the agent to implement a task.

## What it does

Work is organised into numbered **phases**. Each phase is a folder `specs/NN-<kebab-name>/` holding:

| File | Role |
|---|---|
| `plan.md` | The governing spec for the phase: context, binding decisions, design, what does not change, sequencing, risks, and in section 6 the acceptance list: one capability statement per item, with a stable id and a runnable proof. |
| `tasks.md` | The execution breakdown, generated from `plan.md`: dependency-ordered tasks, each with the files it touches, done-when criteria (citing the acceptance ids it proves) and the exact verify command. The last task is the gate. |

One file sits at the repo root: `PROGRESS.md`, the single ordered log for the whole project. Its index
table is the one list of phases, its header carries the per-task entry template, and it has one
`## Phase NN` section per phase with one entry per task and one gate entry that shows the proof output for
every acceptance item.

`CLAUDE.md` binds everything. The skill adds a contract-style set of sections (Purpose, Stack and
Constraints, Architecture, Conventions, Testing, Definition of Done, Working Agreement) by merging them into
whatever `CLAUDE.md` the repo already has. The Architecture section is where the `specs/` layout, the
status header rule and the plan-over-tasks precedence live. There is no separate `specs/README.md`; the
rules have one home.

The skill has four operations:

1. **init**: first-time setup. Reads the repo (language, build and test commands, existing `CLAUDE.md` and
   docs), creates `PROGRESS.md`, creates the first phase, merges the `CLAUDE.md` sections, and adds a
   pointer to the workflow in the repo README.
2. **new-phase `<name>`**: creates the next numbered phase folder with `plan.md` (status `planned`, with
   the acceptance list in section 6) and a `tasks.md` stub, and registers the phase in `PROGRESS.md`.
3. **generate-tasks**: runs a fixed, review-gated prompt against a completed `plan.md` and writes the result
   into `tasks.md`. It stops for your review before anything is implemented.
4. **migrate**: brings a repo scaffolded by an older version of the skill (one with `specs/README.md` and
   `feature_list.json` files) to the current layout. Rules move to `CLAUDE.md` and `PROGRESS.md`, each
   feature list becomes the acceptance list in its plan's section 6, and the old files are removed. Shipped
   phases get a dated migration note instead of a rewrite. It shows the diff and stops before committing.

All output is produced from the templates in `skills/spec-workflow/templates/`, so every repo that uses the
skill gets the same shapes.

## When to reach for it

- You are building out an application's features step by step and want the architecture to stay deliberate
  and documented as it grows.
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

It is more process than a one-off script, a throwaway prototype or a small bug fix needs. For those, just ask
the agent for the change.

## Building a phase

Once you have reviewed `tasks.md`, building is a separate step that you start. In Claude Code the usual way is
[`/goal`](https://code.claude.com/docs/en/goal), which keeps Claude working turn after turn until a condition
is met:

```
/goal read the specs/02-billing/* files, and fully complete all the tasks for phase 02
```

The specs are what make this work: the plan holds the decisions, the task list gives the order and the check for
each task, and the last task is the gate, so "fully complete" has a definition.

`/goal` decides whether the condition is met from what appears in the conversation; it does not open files or
run commands itself. For a long phase, name the evidence you want to see:

```
/goal read the specs/02-billing/* files, and fully complete all the tasks for phase 02. Done when every
task is committed and the gate entry in PROGRESS.md is shown with real output for every acceptance item
```

`/goal` does not change your permission mode, so use auto mode if you want the run to be unattended. To stay
closer to the work, or in an agent without `/goal`, ask for one task at a time: "implement T2 of phase 02".

## What you get

Run a phase to the end, with `/goal` or a comparable prompt, and the task list and contract the skill wrote
steer the agent through it. While it runs:

- **Tasks in order.** One task at a time, in dependency order. The next does not start until the last is
  committed.
- **A fresh subagent per task.** The main session orchestrates and hands each implementation task to a new
  subagent, told to read `CLAUDE.md` first and briefed with only that task, the plan sections it cites and
  the gotchas from earlier tasks. This
  keeps the main context small over a long phase. The main session reviews each diff, re-runs the check
  itself and makes the commit. Simple tasks can go to a faster model and critical ones to the strongest.
- **Checks as it goes.** Each task's verify command runs before the task is called done.

When it finishes, the repo holds:

- **The working feature, with its tests.** Tests ship in the same commit as the behaviour they cover.
- **A readable history.** One small commit per task on `main`, each with a descriptive message, so a change is
  easy to review or revert.
- **A progress record.** `PROGRESS.md` has an entry per task: what changed, the verify command and its real
  output, any deviations or gotchas, and notes for the next task.
- **Proof that it is done.** The gate entry lists every acceptance item with the output that proves it. If
  something could not be proven, the entry says the phase is blocked and why.
- **The design record.** `plan.md`, marked `shipped`, keeps the decisions, non-goals and risks for whoever
  builds the next phase.

These are instructions the agent follows, not something the skill enforces, so read the gate entry before you
rely on the result.

## Common questions

**Will it overwrite my `CLAUDE.md`?**
No. `init` merges the template sections into the existing file. Every existing rule, guardrail and gotcha
survives, either under the matching section or as its own section. Deleting an existing rule is treated as a
bug.

**My repo uses `AGENTS.md`, not `CLAUDE.md`. Does it still work?**
Yes. If the repo has `AGENTS.md` and no `CLAUDE.md`, the skill writes the contract sections into `AGENTS.md`.
If both exist, it merges into the one that holds the rules and does not create a second file.

**What if there is no `CLAUDE.md` yet?**
`init` creates one from the template, filled in for your project.

**Where are the subagent rules, and can I change them?**
The rule is in the Working Agreement section of `CLAUDE.md`, and the execution protocol in each `tasks.md`
lists which tasks go to subagents, which the main session runs and which need you. Edit either one; you see
the assignments when you review the task list. An agent without subagents works through the tasks directly.
If your repo was set up before this rule existed, the next `generate-tasks` adds it to `CLAUDE.md`.

**What if we work with branches and pull requests?**
Committing to `main` is only the default. A protected branch, or a branching rule already in your `CLAUDE.md`,
wins. The agent commits locally and does not push unless you ask or your `CLAUDE.md` says to.

**Can I skip sections of `plan.md`?**
Sections that genuinely do not apply may be dropped, but Context, Design and Verification never are.

**How is a phase declared done?**
The last task in `tasks.md` is the gate. It runs the proof for every acceptance item in the plan's section
6, records each id with its real output in a gate entry in `PROGRESS.md`, and only then flips the plan's
status header to `shipped`. Evidence, not memory. The same rule applies to claiming any task done. There is
no separate feature tracker to keep in sync: the plan defines the list, the log proves it.

**Why is task generation a separate step?**
So you can review the breakdown before the agent implements anything. The generated list ends with the
things the agent found ambiguous, the assumptions it made, and what it is deliberately not building.

**What are the rules during implementation?**
One task at a time. One atomic commit per task, made directly on `main`, with a message that says
specifically what changed: `T4: reject invoices with a negative total`, not `T4: update validation`. Each
task is one idea a person can review in one sitting, at most two source files, tests excluded. Tests ship with the task they cover. The task's `PROGRESS.md` entry is appended before the
commit so it ships in the same commit.

**I set this up with an older version. What changes?**
Say "migrate this repo to the current spec-workflow layout". The skill folds `specs/README.md` into
`CLAUDE.md` and `PROGRESS.md`, turns each `feature_list.json` into the acceptance list in that phase's plan
(same ids, description as statement, steps as proof), removes both old files, and fixes the pointers. It
never re-proves anything: a shipped phase gets a one-line note recording what `passes` said at migration
time. Review the diff, then commit it as one packaging change.

**Where do the templates live?**
In `templates/` next to `SKILL.md`. The skill copies them and fills the `{{PLACEHOLDERS}}`. It never
regenerates the formats from memory, and it never leaves a placeholder in a written file.

## It's working if

After **init**:

- A root `PROGRESS.md` exists with the phase index table and the entry template in its header.
- `specs/01-<name>/` contains `plan.md` and `tasks.md`.
- Each of those docs starts with the status header line
  (`> **Type:** ... · **Phase:** ... · **Milestones:** ... · **Status:** planned`).
- Section 6 of `plan.md` lists acceptance items with ids `P01-001`, `P01-002` and so on, each with a proof
  command.
- `CLAUDE.md` now has the contract sections and still contains every rule it had before.
- No written file contains a leftover `{{PLACEHOLDER}}`.

After **migrate**:

- No `specs/README.md` and no `feature_list.json` remain, and a grep for either name finds only deliberate
  migration notes.
- Every phase's `plan.md` section 6 lists its former features as acceptance items with the same ids.
- `PROGRESS.md` still has every entry it had, plus the two templates in its header.
- `CLAUDE.md` still has every rule it had.

After **generate-tasks**:

- `tasks.md` has a numbered `### T<n>` list, each with Files, Done when and Verify.
- The agent has stopped and asked you to review before implementing.
