# Plan: {{PHASE_TITLE}}

> **Type:** plan · **Phase:** {{NN}} {{Phase Name}} · **Milestones:** {{M#}} · **Status:** planned

This plan is the governing spec for the phase. `CLAUDE.md` rules bind everything.

## 1. Context

{{Why this phase exists: what came before, what it delivers, what depends on it.}}

### Binding decisions ({{who}}, {{date}})

1. {{Decision that shapes the design — with the one-line rationale.}}

### Non-goals

- {{What this phase deliberately does not do, and where that work lives instead.}}

## 2. Design

{{File-level / component-level design. One subsection per area (2.1, 2.2, …).
State the mechanism, not just the intent; name files, parameters, and invariants.}}

## 3. What does not change

{{Recorded because it was checked: files, behaviors, and contracts this phase must
leave untouched — the regression anchors.}}

## 4. Sequencing

{{Build order and why; verification cadence between steps; any stage gates
(e.g. code readiness → rehearsal → production).}}

## 5. Settled and open questions

Settled: {{decisions already made, with pointers}}.

Open, to settle before/at {{stage}}:

- {{Question — who answers it, what blocks on it.}}

## 6. Verification (acceptance list)

The phase is done when every item below has been proven in-turn with output shown,
recorded in the phase's gate entry in `PROGRESS.md`. Ids are stable: tasks cite them in
their Done-when lines. Annotate here if an item is superseded; never delete one.

- **P{{NN}}-001** — {{One sentence, past-tense capability statement.}}
  Proof: `{{the exact command or check, runnable as written}}`
- **P{{NN}}-002** — {{…}}
  Proof: `{{…}}`

Gate: {{the milestone gate definition — e.g. "all P{{NN}}-* proven, build green, tagged
{{M#}}"}}.

## 7. Deviations and supersessions

{{Anything this plan changes about earlier phases' statements or work items —
called out explicitly so reviewers and bookkeeping can track it. Or "none".}}

## 8. Risks

- {{Risk — mitigation.}}
