# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.4.0] - 2026-12-27

### Added

- `scripts/check-version.sh`: fails a pull request that changes a skill or a plugin manifest without raising
  the version.
- `scripts/release-notes.sh`: prints one version's changelog section, used as the GitHub release notes.
- `spec-workflow` docs: a Purpose section on the docs page, and a short version in the README, explaining what
  the workflow is for (a formal, scalable structure for building an application out incrementally) and when
  it is more process than the work needs.
- `spec-workflow` docs: how to build a finished phase with Claude Code's `/goal`, and what you
  have when it finishes.

### Changed

- Merging is releasing: when a merge to `main` raises the version, the `Release` workflow tags it and
  publishes the GitHub release with its notes and ZIPs. Pushing a tag by hand no longer triggers a release.
- `spec-workflow`: a fresh subagent per implementation task is now the default. The rule (self-contained
  brief, model tier per task, orchestrator reviews, re-verifies and commits) is written into the Working
  Agreement in `CLAUDE.md`, and `generate-tasks` assigns every task to a subagent, the orchestrator or the
  operator. It was an optional blank in the `tasks.md` template.
- `spec-workflow`: commit rules in the Working Agreement. Each task is one atomic commit directly on the
  default branch, with a message that says specifically what changed, and is small enough to review in one
  sitting. A protected branch or an existing branching rule wins, and nothing is pushed unless asked.
- `spec-workflow`: the Working Agreement no longer tells the agent to stop after every task when the operator
  asked for the whole phase, for example with `/goal`.
- `spec-workflow`: `init` says outright that it creates `CLAUDE.md` when the repo has no contract file.

### Fixed

- `spec-workflow` docs: the page said the skill has three operations; it has four.

## [0.3.0] - 2026-12-20

### Added

- Release ZIPs: pushing a version tag attaches one ZIP per skill to the GitHub release
  (`.github/workflows/release.yml`, built by `scripts/package-skills.sh`), for upload in the Claude desktop
  app or claude.ai.
- README: install instructions for the Claude desktop app and claude.ai (marketplace, ZIP upload,
  organization-wide).

### Changed

- `spec-workflow`: repos that keep their agent rules in `AGENTS.md` and have no `CLAUDE.md` get the
  contract sections in `AGENTS.md`. When both files exist, the skill merges into the one that holds the
  rules instead of creating a second contract file.

### Fixed

- `spec-workflow`: the description no longer contains `<name>`, which Anthropic's skill spec treats as a
  forbidden XML tag and which could make a claude.ai upload fail.
- `spec-workflow`: `generate-tasks` names `templates/tasks-full.md` as the structure to follow, instead of
  an unnamed "shipped-phase example".
- `scripts/validate-skills.mjs` accepts `disable-model-invocation`, so user-invoked skills pass validation.
- Release ZIPs upload cleanly to claude.ai and the Claude desktop app: `scripts/package-skills.sh` drops
  frontmatter keys those uploads reject (such as `argument-hint`) from the ZIP's copy of `SKILL.md`.
- `scripts/validate-skills.mjs` fails on XML-style tags in a skill's name or description and on the
  reserved words `anthropic` and `claude` in its name, matching Anthropic's skill spec.

## [0.2.1] - 2026-12-20

### Added

- `spec-workflow`: `argument-hint` frontmatter, so `/spec-workflow` shows its operations
  (`init | new-phase <name> | generate-tasks <phase> | migrate`) as you type.

## [0.2.0] - 2026-12-20

### Changed

- `spec-workflow`: `init` no longer creates `specs/README.md`. Its content was a restatement of
  `CLAUDE.md`, `PROGRESS.md` and the skill itself, and its phase index duplicated the one in
  `PROGRESS.md`. The `specs/` layout, status header rule and precedence now live only in the
  `CLAUDE.md` Architecture section; the per-task entry template lives only in the `PROGRESS.md` header;
  `PROGRESS.md`'s index table is the one list of phases. `new-phase` registers a phase in `PROGRESS.md`
  only. Repos scaffolded by 0.1.0 can delete their `specs/README.md` and drop the references to it.
- `spec-workflow`: `new-phase` no longer creates `feature_list.json`. Nothing consumed the file and no
  operation ever updated it, so it stayed `passes: false` on shipped work. The acceptance list now lives
  in `plan.md` §6 with stable `P<NN>-<NNN>` ids and a runnable proof per item; tasks cite the ids they
  prove in Done-when; the last task of a phase is the gate, which records every proof's output in a gate
  entry in `PROGRESS.md` before the plan's status header flips to `shipped`. Repos scaffolded by 0.1.0 can
  move their feature statements into `plan.md` §6 and delete `feature_list.json`.
- `spec-workflow`: `templates/specs-README.md` and `templates/feature_list.json` removed (five templates
  remain).
- `spec-workflow`: the skill now only authors documents. Every operation ends once its documents are
  written (for `new-phase`, at the T1 scaffold commit), and `generate-tasks` ends the turn after reporting
  the task list. Starting any task from a generated `tasks.md` needs a separate, explicit instruction in a
  later message, even when a plan-mode plan listing those tasks was approved.

### Added

- `spec-workflow`: `migrate` operation. Brings a repo scaffolded by 0.1.0 to the current layout: folds
  `specs/README.md` into `CLAUDE.md` and `PROGRESS.md`, turns each `feature_list.json` into the acceptance
  list in its plan's §6, removes both files, fixes pointers, and stops for review before committing.
  Shipped phases get a dated migration note, never a rewrite.

## [0.1.0] - 2026-09-12

### Added

- `spec-workflow` skill: `init`, `new-phase <name>` and `generate-tasks` operations, with the seven templates
  they copy from.
- Claude Code plugin manifest (`.claude-plugin/plugin.json`) and a single-plugin marketplace
  (`.claude-plugin/marketplace.json`) so the repo installs with `/plugin marketplace add weststack-io/ws-skills`.
- Codex metadata for each skill (`agents/openai.yaml`).
- `scripts/validate-skills.mjs`: zero-dependency validator for skill frontmatter, manifests, docs pages and
  line endings.
- `scripts/link-skills.ps1` and `scripts/link-skills.sh`: link the checkout into your agent's skills
  directory for local development.
- GitHub Actions `Validate` workflow running the validator and `claude plugin validate --strict`.

[Unreleased]: https://github.com/weststack-io/ws-skills/compare/v0.4.0...HEAD
[0.4.0]: https://github.com/weststack-io/ws-skills/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/weststack-io/ws-skills/compare/v0.2.1...v0.3.0
[0.2.1]: https://github.com/weststack-io/ws-skills/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/weststack-io/ws-skills/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/weststack-io/ws-skills/releases/tag/v0.1.0
