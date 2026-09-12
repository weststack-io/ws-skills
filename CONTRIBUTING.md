# Contributing

Thanks for helping. This file covers the mechanics. The rules a change must keep are in
[AGENTS.md](AGENTS.md).

## Adding a skill

1. Create `skills/<name>/SKILL.md`. Frontmatter is `name` (equal to the folder name) and `description`
   (what it does and when to use it, under 1024 characters). Keep the body under 500 lines.
2. Add `skills/<name>/agents/openai.yaml`:

   ```yaml
   interface:
     display_name: "Human Readable Name"
     short_description: "One line for the Codex skill picker."
   ```

3. Add `docs/<name>.md` with four sections: What it does, When to reach for it, Common questions, It's
   working if.
4. Add the skill to the Skills section of `README.md` (name linked to its `SKILL.md`, a one-line
   description, a link to the docs page) under Model-invoked or User-invoked.
5. Add `"./skills/<name>"` to `skills` in `.claude-plugin/plugin.json`.
6. Add a line under `Unreleased` in `CHANGELOG.md`.
7. Run the validators (below) and open a pull request. One skill per pull request.

## Editing a skill

- Change behaviour and packaging in separate commits.
- Template files keep their `{{PLACEHOLDER}}` tokens.
- Add a `CHANGELOG.md` line for any behaviour change.

## Running the validators

From the repo root:

```bash
node scripts/validate-skills.mjs --strict
claude plugin validate . --strict
claude plugin validate ./skills --strict
```

The first needs Node 22 or newer and no packages. The others need the Claude Code CLI
(`npm install -g @anthropic-ai/claude-code`). CI runs the same three commands on every pull request.

## Trying your change locally

Link the checkout into your agent's skills directory so edits are live:

```powershell
.\scripts\link-skills.ps1          # Windows
```

```bash
./scripts/link-skills.sh           # macOS, Linux, WSL
```

Run with `-Unlink` / `--unlink` to put plain copies back.

## Style

- UTF-8 without BOM, LF line endings. `.gitattributes` handles this on commit and the validator fails on
  CRLF.
- Skill descriptions are written for a model: what the skill does, then the phrases that should trigger it.
- Docs pages are written for a person who has not read the `SKILL.md`.

## Versioning

Releases follow [Semantic Versioning](https://semver.org/) and the procedure in
[AGENTS.md](AGENTS.md#releasing). Contributors do not bump the version; maintainers do it at release time.
