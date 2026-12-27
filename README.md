# ws-skills

Weststack's agent skills for Claude Code, Codex, Cursor and any other agent that reads `SKILL.md`.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Validate](https://github.com/weststack-io/ws-skills/actions/workflows/validate.yml/badge.svg)](https://github.com/weststack-io/ws-skills/actions/workflows/validate.yml)
[![skills.sh](https://skills.sh/b/weststack-io/ws-skills)](https://skills.sh/weststack-io/ws-skills)

A skill is a small, self-contained folder of instructions, plus any templates or scripts it needs, that an
agent loads when a task matches. Everything here is plain Markdown you can read, copy and adapt. MIT licensed.

## Skills

Skills split on one axis: who can invoke them. **User-invoked** skills run only when you type their name.
**Model-invoked** skills can be typed by you or picked up automatically by the agent when a task fits.

### Model-invoked

- **[spec-workflow](skills/spec-workflow/SKILL.md)**: set up or extend a spec-driven phase workflow in a
  repo: numbered `specs/NN-<name>/` folders (`plan.md` with an acceptance list, `tasks.md`), a root
  `PROGRESS.md` log, and a contract-style `CLAUDE.md`. [Docs](docs/spec-workflow.md).

### User-invoked

None yet.

## Installation

Pick one route. Installing the plugin *and* copying the files gives you every skill twice.

<details>
<summary><strong>Claude Code (plugin, managed updates)</strong></summary>

Inside a Claude Code session:

```
/plugin marketplace add weststack-io/ws-skills
/plugin install ws-skills@weststack
```

Or from a terminal:

```bash
claude plugin marketplace add weststack-io/ws-skills
claude plugin install ws-skills@weststack
```

Restart Claude Code. The skills show up in `/skills` as `ws-skills:<name>`.

Update later with:

```bash
claude plugin marketplace update weststack
claude plugin update ws-skills@weststack
```

Uninstall with `claude plugin uninstall ws-skills@weststack`.

</details>

<details>
<summary><strong>Claude desktop app and claude.ai</strong></summary>

Two routes. Both need code execution on: Settings > Capabilities > "Code execution and file creation"
(on Team and Enterprise plans an owner may need to allow skills first).

**Add this repo as a marketplace (updates in place).** Open **Plugins** in the sidebar (**Customize** on
older layouts), choose **Add marketplace**, enter `weststack-io/ws-skills`, then install **ws-skills**. Click
**Update** on the marketplace later to pick up new versions. Plugins from a marketplace load in Cowork and
the Code tab.

**Upload a skill ZIP (also works in Chat).** Download `<skill>.zip` from the
[latest release](https://github.com/weststack-io/ws-skills/releases/latest), then go to **Plugins** >
**Add** > **Upload plugin** and choose the file. Do not unzip it or rezip it yourself: the archive holds
the skill folder, whose name must match the skill's `name`. An upload does not update itself; upload the
new ZIP after each release.

**For a whole organization (Team, Enterprise).** An owner adds `weststack-io/ws-skills` under
**Organization settings** > **Plugins** > **Marketplaces** and can mark ws-skills as required, so every member
gets it without installing anything.

</details>

<details>
<summary><strong>Any agent via skills.sh (Claude Code, Codex, Cursor, Cline, OpenCode, ...)</strong></summary>

```bash
npx skills@latest add weststack-io/ws-skills
```

The installer asks which skills to install and which agents to target. Useful variants:

```bash
# Just one skill
npx skills@latest add weststack-io/ws-skills --skill spec-workflow

# Global install for Claude Code, no prompts
npx skills@latest add weststack-io/ws-skills --skill spec-workflow -a claude-code -g -y

# Refresh installed skills later
npx skills@latest update
```

The files land in your project (or your home directory with `-g`) as ordinary files you own and can edit.

</details>

<details>
<summary><strong>Manual copy</strong></summary>

Clone the repo and copy a skill folder into the directory your agent scans. Copy the whole folder:
`SKILL.md` loads `templates/` relative to itself.

```bash
git clone https://github.com/weststack-io/ws-skills
cp -r ws-skills/skills/spec-workflow ~/.claude/skills/        # Claude Code, user level
```

```powershell
git clone https://github.com/weststack-io/ws-skills
Copy-Item -Recurse ws-skills\skills\spec-workflow "$HOME\.claude\skills\"
```

For a single project use `.claude/skills/` inside that project instead. Other agents scan their own
directory (for example `.agents/skills/` for Cursor, Cline and OpenCode); drop the same folder there.

</details>

## Using spec-workflow

Use it to give a project a formal, scalable structure for its software architecture and to build the
application out incrementally. Each feature, or group of related features, becomes a numbered phase that is
designed, broken into tasks, built and proven before the next one builds on it. The
[docs page](docs/spec-workflow.md#purpose) says more about the intent and when it is worth the process.

The skill is model-invoked, so describe what you want and the agent picks it up. In Claude Code you can
also type `/spec-workflow`. In a new project the operations run in this order:

1. **init** (once per repo). Say: "Set up the spec workflow in this repo; the first phase is `<name>`."
   The skill reads the repo first, then creates a root `PROGRESS.md` and `specs/01-<name>/` with
   `plan.md` and a `tasks.md` stub. It adds the contract
   sections to `CLAUDE.md` (creating it if there is none) and a pointer to the workflow in your README.
2. **Fill in `plan.md`.** Context, Design and Verification are mandatory. The other sections can be
   dropped when they genuinely do not apply.
3. **generate-tasks.** Say: "Generate tasks.md for phase 01 from its plan." The skill writes a
   dependency-ordered task list (files touched, done-when criteria and the exact verify command for each
   task) and stops for your review before anything is implemented.
4. **Build the phase.** Once you are happy with the task list, start the work yourself. In Claude Code, use
   [`/goal`](https://code.claude.com/docs/en/goal) to run the whole phase:
   `/goal read the specs/01-<name>/* files, and fully complete all the tasks for phase 01`. See
   [Building a phase](docs/spec-workflow.md#building-a-phase). You end up with the feature and its tests, one
   commit per task, a `PROGRESS.md` entry for each task, and a gate entry that proves every acceptance item
   ([what you get](docs/spec-workflow.md#what-you-get)).
5. **new-phase** for every later phase. Say: "Add a new spec phase called `<name>`." Then repeat steps 2
   to 4.

Set up with an older version of the skill? Say: "Migrate this repo to the current spec-workflow layout."
The **migrate** operation moves the old `specs/README.md` and `feature_list.json` content to where it now
lives and stops for your review before committing.

**`CLAUDE.md` is merged, never overwritten.** `init` folds the sections from
`templates/CLAUDE-sections.md` into whatever `CLAUDE.md` already exists. Every existing rule, guardrail and
gotcha is kept, placed under the matching section or left as its own section.

See [docs/spec-workflow.md](docs/spec-workflow.md) for what each operation produces and how to tell it
worked.

## Keeping skills current

- Plugin users: `claude plugin marketplace update weststack`, then `claude plugin update ws-skills@weststack`.
- skills.sh users: `npx skills@latest update`.
- Claude desktop: click **Update** on the `weststack-io/ws-skills` marketplace, or upload the new ZIP from
  the latest release.
- Contributors: `scripts/link-skills.ps1` (Windows) or `scripts/link-skills.sh` (macOS, Linux, WSL) links
  every skill in this checkout into `~/.claude/skills`, so `git pull` updates the live skill. Do not also
  keep the plugin installed, or the skill shows up twice.

## Repository layout

```
skills/<name>/        one folder per skill: SKILL.md, agents/openai.yaml, plus any templates or scripts
docs/<name>.md        human-facing page per skill
.claude-plugin/       plugin.json (Claude Code plugin) and marketplace.json (this repo as a marketplace)
scripts/              validate-skills.mjs, check-version.sh, release-notes.sh, package-skills.sh,
                      link-skills.ps1, link-skills.sh
AGENTS.md             rules for maintainers and for agents editing this repo
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). The short version: one skill per pull request, and run
`node scripts/validate-skills.mjs --strict` plus the other checks listed there before pushing. A pull request
that changes a skill also raises the version, and merging it publishes the release.

## License

[MIT](LICENSE). Copyright (c) 2026 Weststack.
