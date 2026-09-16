# PROGRESS — {{PROJECT_NAME}}

Single ordered progress log for the whole project: one `## Phase NN` section per phase,
oldest first. The index table below is the one list of phases; add a row and a section
for each new phase. Layout and precedence rules live in `CLAUDE.md` (Architecture).

Every task entry follows this template. `Verify` is the command run in the same turn as
the claim, with its real output — evidence, not memory.

```markdown
### T<n> — <title> (YYYY-MM-DD)
- Did: <what changed>
- Verify: <command run this turn> → <real output>
- Deviations/gotchas: <or "none">
- Next-task notes: <or "none">
```

A phase closes with one gate entry that proves every acceptance item from its
`plan.md §6`:

```markdown
### <M#> gate (YYYY-MM-DD)
- P<NN>-001: <proof command> → <real output>
- P<NN>-002: …
- Result: shipped | blocked on <id> — <why>
```

| Phase | Specs | Milestones | Status |
|---|---|---|---|
| {{NN}} {{Phase Name}} | `specs/{{NN}}-{{kebab-name}}/` | {{M#}} | planned — specs committed {{date}} |

---

## Phase {{NN}} — {{Phase Name}} ({{M#}})

*(no entries yet)*
