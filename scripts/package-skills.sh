#!/usr/bin/env bash
# package-skills.sh: build one ZIP per skill for upload to Claude (desktop app or claude.ai).
#
# Usage: scripts/package-skills.sh [out-dir]     (default out-dir: dist/)
#
# Each skills/<name>/ (or skills/<bucket>/<name>/) with a SKILL.md becomes <out-dir>/<name>.zip, with the
# skill folder at the root of the archive (<name>/SKILL.md, <name>/templates/...). Claude rejects an upload
# whose folder name does not match the skill's `name`, so the folder is zipped whole, never its contents.
# The release workflow runs this script and attaches the ZIPs to the GitHub release.

set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd -P)"
out="${1:-$root/dist}"
mkdir -p "$out"
out="$(cd "$out" && pwd -P)"

command -v zip >/dev/null || { echo "package-skills: zip is not installed" >&2; exit 2; }

count=0
while IFS= read -r skill_md; do
  dir="$(dirname "$skill_md")"
  name="$(basename "$dir")"
  zip_path="$out/$name.zip"
  rm -f "$zip_path"
  (cd "$(dirname "$dir")" && zip -qrX "$zip_path" "$name" -x '*.DS_Store' -x '*Thumbs.db')
  echo "$zip_path"
  count=$((count + 1))
done < <(find "$root/skills" -mindepth 2 -maxdepth 3 -name SKILL.md | sort)

if [ "$count" = 0 ]; then echo "package-skills: no skills found under skills/" >&2; exit 1; fi
