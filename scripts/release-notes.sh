#!/usr/bin/env bash
# release-notes.sh: print one version's section of CHANGELOG.md, without its heading.
#
# Usage: scripts/release-notes.sh <version> [changelog]
#   version    for example 0.4.0 (no leading v)
#   changelog  default: CHANGELOG.md in this checkout
#
# Fails if the section is missing or empty. The release workflow uses the output as the release notes.

set -euo pipefail

version="${1:?usage: release-notes.sh <version> [changelog]}"
changelog="${2:-$(dirname "$0")/../CHANGELOG.md}"

# A section runs to the next version heading, or to the compare links at the bottom of the file.
# $(...) trims trailing blank lines; the sed drops leading ones.
notes="$(awk -v heading="## [$version]" '
  index($0, heading) == 1 { on = 1; next }
  on && (/^## \[/ || /^\[[^]]+\]: /) { exit }
  on { print }
' "$changelog" | sed '/./,$!d')"

if [ -z "$notes" ]; then
  echo "release-notes: $changelog has no entries under \"## [$version]\"" >&2
  exit 1
fi
printf '%s\n' "$notes"
