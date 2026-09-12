# specs/ — layout and conventions

Documentation is organized by **phase**: one numbered folder per feature set, in
chronological order. This file is the contract for how new phases are added.

## Layout

```
specs/
  README.md                  this file
  01-{{FIRST_PHASE_NAME}}/   {{M1}}  {{one-line phase summary}} (plan, tasks, feature_list)
```

Project-wide progress is logged in the tracked root **`PROGRESS.md`** — one
`## Phase NN` section per phase, oldest first, with a status index at the top.

## Files inside a phase folder (fixed names)

| File | Role | Required |
|---|---|---|
| `spec.md` | Functional requirements — the **what** (FRs, acceptance criteria, non-goals) | when the phase has requirements of its own |
| `plan.md` | Implementation design — the **how** (file-level design, sequencing, risks) | yes (may double as the governing spec) |
| `tasks.md` | Execution breakdown (per-task Files / Done-when / Verify) | for task-protocol phases |
| `feature_list.json` | Structured feature tracking (schema below) | yes |

Precedence within a phase: `spec.md` wins over `plan.md` wins over `tasks.md`, except
where a plan section is explicitly marked as an operator-approved deviation. `CLAUDE.md`
rules bind everything.

## Naming a new phase

1. Next number, kebab-case feature name: `specs/NN-<feature-name>/`.
2. Start every doc with the status header block:
   ```markdown
   > **Type:** spec | plan | tasks · **Phase:** NN <Name> · **Milestones:** M<a>–M<b> · **Status:** planned | in progress | shipped <date>
   ```
   Update **Status** at each gate — stale "planned" headers on shipped work are bugs.
3. Add a `## Phase NN` section to `PROGRESS.md` and a row to its index table.
4. Cross-reference other docs by **relative path + section anchor** — never by line
   number; line numbers rot.

## feature_list.json schema

```json
{
  "version": 1,
  "generated_by": "<model or author>",
  "generated_at": "<ISO 8601 UTC>",
  "note": "<optional provenance>",
  "total_features": 0,
  "features": [
    {
      "id": "P<phase>-<NNN>",
      "category": "<area slug>",
      "description": "<one sentence, past-tense capability statement>",
      "steps": ["<how to verify it, concretely>"],
      "passes": true
    }
  ]
}
```

`passes` means *verified working* — evidence shown in-turn, not memory. Blocked or
not-yet-done items stay `passes: false` with the blocker in `description`. Keep
`total_features` equal to `features.length` (`python -m json.tool` must pass).

## PROGRESS.md entry template (per task)

```markdown
### T<n> — <title> (YYYY-MM-DD)
- Did: <what changed>
- Verify: <command run this turn> → <real output>
- Deviations/gotchas: <or "none">
- Next-task notes: <or "none">
```

## Standing rules (from CLAUDE.md — restated because they bind docs too)

{{PROJECT_STANDING_RULES — the repo's non-negotiables, e.g. protected files, never-run
commands, evidence-in-turn, build-clean-before-commit}}
