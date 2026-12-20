#!/usr/bin/env bash
# package-skills.sh: build one ZIP per skill for upload to Claude (desktop app or claude.ai).
#
# Usage: scripts/package-skills.sh [out-dir] [repo-root]
#   out-dir    where the ZIPs go (default: dist/ under repo-root)
#   repo-root  checkout whose skills/ to package (default: the parent of this script's directory). The
#              release workflow passes a tag's checkout here, so older tags package with this script.
#
# Each skills/<name>/ (or skills/<bucket>/<name>/) with a SKILL.md becomes <out-dir>/<name>.zip, with the
# skill folder at the root of the archive (<name>/SKILL.md, <name>/templates/...). Claude rejects an upload
# whose folder name does not match the skill's `name`, so the folder is zipped whole, never its contents.
# The release workflow runs this script and attaches the ZIPs to the GitHub release.
#
# Uploads to claude.ai and the Claude desktop app accept only these frontmatter keys: name, description,
# license, compatibility, metadata, allowed-tools. Any other key (argument-hint, disable-model-invocation,
# when_to_use, ...) is a hard error there, though Claude Code uses them. So the ZIP gets a copy of SKILL.md
# with those keys removed; the repo copy and the plugin install keep them.

set -euo pipefail

root="$(cd "${2:-$(dirname "$0")/..}" && pwd -P)"
out="${1:-$root/dist}"
mkdir -p "$out"
out="$(cd "$out" && pwd -P)"

command -v zip >/dev/null || { echo "package-skills: zip is not installed" >&2; exit 2; }

# Print SKILL.md with every top-level frontmatter key outside the upload allowlist removed, together with
# its indented continuation lines. The body after the closing --- is copied unchanged.
strip_frontmatter() {
  awk '
    BEGIN { split("name description license compatibility metadata allowed-tools", k, " "); for (i in k) allowed[k[i]] = 1 }
    NR == 1 && $0 == "---" { in_fm = 1; print; next }
    in_fm && $0 == "---" { in_fm = 0; print; next }
    in_fm {
      if (match($0, /^[A-Za-z0-9_-]+:/)) { key = substr($0, 1, RLENGTH - 1); keep = (key in allowed) }
      if (keep) print
      next
    }
    { print }
  ' "$1"
}

count=0
while IFS= read -r skill_md; do
  dir="$(dirname "$skill_md")"
  name="$(basename "$dir")"
  zip_path="$out/$name.zip"
  rm -f "$zip_path"
  stage="$(mktemp -d)"
  cp -R "$dir" "$stage/$name"
  strip_frontmatter "$dir/SKILL.md" > "$stage/$name/SKILL.md"
  (cd "$stage" && zip -qrX "$zip_path" "$name" -x '*.DS_Store' -x '*Thumbs.db')
  rm -rf "$stage"
  echo "$zip_path"
  count=$((count + 1))
done < <(find "$root/skills" -mindepth 2 -maxdepth 3 -name SKILL.md | sort)

if [ "$count" = 0 ]; then echo "package-skills: no skills found under skills/" >&2; exit 1; fi
