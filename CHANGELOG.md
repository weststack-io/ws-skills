# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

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

[Unreleased]: https://github.com/weststack-io/ws-skills/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/weststack-io/ws-skills/releases/tag/v0.1.0
