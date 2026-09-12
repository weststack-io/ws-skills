#!/usr/bin/env bash
# link-skills.sh: symlink every skill in this checkout into your agent skills directories.
#
# Usage: scripts/link-skills.sh [--unlink] [--force] [--include-agents-dir]
#
#   default               link into ~/.claude/skills (Claude Code)
#   --include-agents-dir  also link into ~/.agents/skills (Codex, Cursor, Cline, OpenCode)
#   --unlink              remove the symlinks this script made and restore plain copies
#   --force               replace links that point elsewhere; back up differing plain folders
#                         to <base>-backup/<name>.bak-<timestamp> (outside the skills folder,
#                         so the backup is not loaded as a skill) before linking
#
# Existing entries: a symlink to the repo copy is left alone; a symlink elsewhere is refused
# (use --force); a plain folder whose files all match the repo copy is replaced (the repo may
# carry extra files); a plain folder that differs is refused with the differences listed
# (use --force to back it up).
#
# Windows: use scripts/link-skills.ps1 instead. Git Bash `ln -s` silently copies unless
# Developer Mode is on and MSYS=winsymlinks:nativestrict is set.

set -euo pipefail

unlink_mode=0; force=0; include_agents=0
for a in "$@"; do
  case "$a" in
    --unlink) unlink_mode=1 ;;
    --force) force=1 ;;
    --include-agents-dir) include_agents=1 ;;
    -h|--help) sed -n '2,17p' "$0"; exit 0 ;;
    *) echo "unknown option: $a" >&2; exit 2 ;;
  esac
done

repo_skills="$(cd "$(dirname "$0")/../skills" && pwd -P)"
bases=("$HOME/.claude/skills")
if [ "$include_agents" = 1 ]; then bases+=("$HOME/.agents/skills"); fi

failures=0

for base in "${bases[@]}"; do
  mkdir -p "$base"
  for dir in "$repo_skills"/*/; do
    dir="${dir%/}"
    [ -f "$dir/SKILL.md" ] || continue
    name="$(basename "$dir")"
    link="$base/$name"

    if [ "$unlink_mode" = 1 ]; then
      if [ -L "$link" ]; then
        rm "$link"                      # removes the link only, never the target
        cp -r "$dir" "$link"
        echo "$link: unlinked, plain copy restored"
      elif [ -e "$link" ]; then
        echo "$link: not a link, left alone"
      else
        echo "$link: absent"
      fi
      continue
    fi

    if [ ! -e "$link" ] && [ ! -L "$link" ]; then
      ln -s "$dir" "$link"
      echo "$link: linked"
    elif [ -L "$link" ]; then
      current="$(readlink -f "$link" || true)"
      if [ "$current" = "$dir" ]; then
        echo "$link: already linked"
      elif [ "$force" = 1 ]; then
        rm "$link"; ln -s "$dir" "$link"
        echo "$link: relinked (was -> $current)"
      else
        echo "$link: REFUSED, links elsewhere ($current); rerun with --force" >&2
        failures=$((failures + 1))
      fi
    else
      # Lines "Only in <repo copy>" mean the repo has extra files; nothing is lost by replacing.
      if [ -z "$(diff -rq "$dir" "$link" | grep -v -F "Only in $dir" || true)" ]; then
        rm -rf "$link"                  # plain folder; every file in it matches the repo copy
        ln -s "$dir" "$link"
        echo "$link: replaced matching copy"
      elif [ "$force" = 1 ]; then
        backup_base="$(dirname "$base")/$(basename "$base")-backup"
        mkdir -p "$backup_base"
        bak="$backup_base/$name.bak-$(date +%Y%m%d-%H%M%S)"
        mv "$link" "$bak"; ln -s "$dir" "$link"
        echo "$link: backed up to $bak, linked"
      else
        echo "$link: REFUSED, plain folder differs from the repo copy:" >&2
        diff -rq "$dir" "$link" | grep -v -F "Only in $dir" >&2 || true
        echo "  copy your changes into the repo first, or rerun with --force" >&2
        failures=$((failures + 1))
      fi
    fi
  done
done

if [ "$failures" != 0 ]; then exit 1; fi
