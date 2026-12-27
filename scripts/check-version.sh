#!/usr/bin/env bash
# check-version.sh: fail if skills changed since the last release but the version did not.
#
# Usage: scripts/check-version.sh
#
# Merging to main releases whatever version plugin.json holds, and an installed plugin only updates when that
# version changes. So a change to skills/ or .claude-plugin/ must come with a new version. Checks that:
#   - the version is not lower than the newest vX.Y.Z tag
#   - if the version is already tagged, skills/ and .claude-plugin/ are identical to that tag
#   - CHANGELOG.md has entries for the version
#
# Compares committed files (HEAD), and needs the release tags: run `git fetch --tags` first.

set -euo pipefail

cd "$(dirname "$0")/.."

version="$(node -p 'JSON.parse(fs.readFileSync(".claude-plugin/plugin.json", "utf8")).version')"
latest="$(git tag --list 'v[0-9]*' | sed 's/^v//' | sort -V | tail -n 1)"

if [ -z "$latest" ]; then
  echo "check-version: no release tags found; run git fetch --tags" >&2
  exit 1
fi

if [ "$(printf '%s\n%s\n' "$version" "$latest" | sort -V | tail -n 1)" != "$version" ]; then
  echo "check-version: version $version is lower than the latest release, $latest" >&2
  exit 1
fi

if [ "$version" = "$latest" ]; then
  changed="$(git diff --name-only "v$version" HEAD -- skills .claude-plugin)"
  if [ -n "$changed" ]; then
    echo "check-version: $version is already released, but these files have changed since:" >&2
    printf '%s\n' "$changed" | sed 's/^/  /' >&2
    echo "Raise the version (see Releasing in AGENTS.md)." >&2
    exit 1
  fi
fi

scripts/release-notes.sh "$version" >/dev/null

if [ "$version" = "$latest" ]; then
  echo "check-version: $version is already released and no skill has changed; merging releases nothing"
else
  echo "check-version: merging releases $version (latest is $latest)"
fi
