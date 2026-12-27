# AGENTS.md

Rules for anyone, human or agent, editing this repository. There is no root `CLAUDE.md`: a plugin-root
`CLAUDE.md` fails `claude plugin validate --strict`, because plugins do not ship it as context. Claude Code
does not load this file automatically, so point your agent at it when you start working here.

## What this repo is

`ws-skills` packages Weststack's agent skills. The skill content under `skills/` is the product. Everything
else (manifests, docs, scripts, CI) is packaging that keeps the skills installable and consistent.

## Layout invariants

- Every skill is a folder `skills/<name>/` containing `SKILL.md`. The `name` in its frontmatter must equal
  the folder name: lowercase letters, digits and single hyphens, at most 64 characters.
- Frontmatter is `name` and `description`. `argument-hint`, `allowed-tools`, `license` and `metadata` are
  allowed when useful. A user-invoked skill sets `disable-model-invocation: true` so the agent never picks
  it up on its own; list it under User-invoked in the README. Never add `compatibility`:
  `claude plugin validate --strict` rejects it.
- `name` and `description` contain no XML-style tags such as `<name>` (write `NN-name`, not `NN-<name>`),
  and `name` does not contain `anthropic` or `claude`. Anthropic's skill spec rejects both.
- Uploads to claude.ai and the Claude desktop app accept only `name`, `description`, `license`,
  `compatibility`, `metadata` and `allowed-tools`. `scripts/package-skills.sh` strips every other key from the
  ZIP's copy of `SKILL.md`, so Claude Code-only keys such as `argument-hint` are fine in the repo, but the
  skill must still make sense without them.
- `description` is under 1024 characters and says both what the skill does and when to use it, including
  the trigger phrases a model would match on.
- `SKILL.md` stays under 500 lines. Long reference material goes in files next to it, linked by relative
  path.
- Every skill under `skills/` must also:
  1. appear in the Skills section of `README.md`, with the name linked to its `SKILL.md`;
  2. be listed in `.claude-plugin/plugin.json` under `skills`;
  3. have `agents/openai.yaml` with `interface.display_name` and `interface.short_description` (Codex);
  4. have a human-facing page at `docs/<name>.md`;
  5. get a line in `CHANGELOG.md`, under the version that releases it.
- Template files (for example `skills/spec-workflow/templates/`) keep their `{{PLACEHOLDER}}` tokens. Never
  fill them in here; the skill fills them when it runs. `SKILL.md` bodies must not contain `{{...}}`
  outside code spans.
- Folder names a skill references are load-bearing. `spec-workflow`'s `SKILL.md` says templates live in
  `templates/`, so that folder is not renamed to `assets/` even though the Agent Skills spec suggests it.
- All files are UTF-8 without BOM and use LF line endings. `.gitattributes` enforces this on commit and the
  validator fails on any `\r`.

## Validation

After touching anything under `skills/`, `.claude-plugin/`, `docs/` or the README, run all four from the
repo root and fix every finding before committing:

```bash
node scripts/validate-skills.mjs --strict
claude plugin validate . --strict
claude plugin validate ./skills --strict
scripts/check-version.sh   # after committing: compares HEAD with the last release tag
```

`claude plugin validate .` runs in marketplace mode: it validates `marketplace.json`, follows `source: "./"` into
`plugin.json` and checks that too (unknown fields, version agreement). Do not add a root `CLAUDE.md`: both
modes warn that it is not shipped as plugin context, and `--strict` fails on that warning.

Always validate the repo checkout, not `~/.claude/skills`: the component scanner skips linked folders.

## Commit discipline

- Keep packaging changes and skill behaviour changes in separate commits, so a skill's diff stays
  reviewable on its own.
- A behaviour change to a skill gets a `CHANGELOG.md` line.
- Entries already released in `CHANGELOG.md` are records: append, do not rewrite.

## Releasing

Merging is releasing. A pull request that changes anything under `skills/` or `.claude-plugin/` also raises
the version, because an installed plugin only updates when its version changes. In that pull request, make a
last commit, `Release x.y.z`, that:

1. sets `version` in `.claude-plugin/plugin.json` and `plugins[0].version` in
   `.claude-plugin/marketplace.json` to the same value (the validator checks they match);
2. moves the `Unreleased` items in `CHANGELOG.md` under `## [x.y.z] - YYYY-MM-DD` and updates the compare
   links at the bottom. That section becomes the GitHub release notes.

`scripts/check-version.sh` fails the pull request if the version was not raised. When it merges, the `Release`
workflow validates the commit, builds one ZIP per skill with `scripts/package-skills.sh`, and publishes the
GitHub release with its `vx.y.z` tag, notes and ZIPs. Do not create tags or releases by hand. Those ZIPs are
what Claude desktop and claude.ai users upload.

A pull request that touches only docs, scripts or CI does not need a new version, and merging it releases
nothing. Its changelog lines, if any, wait under `Unreleased` for the next release.

If another pull request releases your version number first, merge `main` into your branch and take the next
one. If a release run fails, fix the cause and re-run it (Actions > Release). To rebuild the ZIPs of an older
release, run the workflow by hand (Actions > Release > Run workflow) with its tag.

Patch for wording fixes, minor for a new skill or a new operation in an existing skill, major for a change
that breaks what a skill produces in a user's repo.

## Moving to bucket folders later

When there are enough skills to group (for example `skills/engineering/`, `skills/productivity/`), move the
folder, then update its path in `plugin.json`, its README link and its docs link. The validator discovers
skills up to two levels deep, so nothing else changes.

## Local development

`scripts/link-skills.ps1` (Windows, junctions, no admin needed) or `scripts/link-skills.sh` (macOS, Linux,
WSL) links every `skills/<name>` into `~/.claude/skills/<name>` so a `git pull` updates the live skill. Do
not also keep the plugin installed from a local marketplace; Claude Code would load the skill twice.
