#!/usr/bin/env bash
# Links the skills in this repo into ~/.claude/skills so Claude Code can use them.
#
# Each skill becomes a symlink, so edits in the repo show up straight away.
# Re-run after adding, renaming or removing a skill. Real folders, and links
# that point outside this repo, are never touched.
#
# This is the macOS/Linux twin of link-skills.ps1. On Windows use that one:
# Git Bash's ln -s copies folders instead of linking them.
#
# Usage: scripts/link-skills.sh [options]
#   --include-misc    Also link the skills in skills/misc.
#   --uninstall       Remove every link that points into this repo, and add none.
#   --dest DIR        Where to create the links. Defaults to ~/.claude/skills.
#   -n, --dry-run     Say what would change, and change nothing.
#   -h, --help        Show this help.

set -eo pipefail

include_misc=0
uninstall=0
dry_run=0
dest="$HOME/.claude/skills"

usage() { sed -n '2,/^$/s/^# \{0,1\}//p' "$0"; }

while [ $# -gt 0 ]; do
    case "$1" in
        --include-misc) include_misc=1 ;;
        --uninstall) uninstall=1 ;;
        --dest)
            [ $# -ge 2 ] || { echo "--dest needs a directory" >&2; exit 2; }
            dest="$2"; shift ;;
        --dest=*) dest="${1#--dest=}" ;;
        -n|--dry-run) dry_run=1 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)
        echo "On Windows, run scripts/link-skills.ps1 instead: ln -s here copies rather than links." >&2
        exit 1 ;;
esac

repo="$(cd "$(dirname "$0")/.." && pwd -P)"
skills_root="$repo/skills"

# In a linked worktree .git is a file, not a folder. Links made from one would
# break when the worktree is deleted.
if [ "$uninstall" -eq 0 ] && [ -f "$repo/.git" ]; then
    echo "This is a git worktree ($repo). Run the script from the main checkout instead." >&2
    exit 1
fi

# Wanted skills as parallel arrays, sorted by name. Plain arrays keep this
# working on the bash 3.2 that macOS ships.
names=()
sources=()
if [ "$uninstall" -eq 0 ]; then
    while IFS=$'\t' read -r name source; do
        rel="${source#"$skills_root"/}"
        bucket="${rel%%/*}"
        if [ "$bucket" = misc ] && [ "$include_misc" -eq 0 ]; then continue; fi

        count=${#names[@]}
        if [ "$count" -gt 0 ] && [ "${names[count-1]}" = "$name" ]; then
            echo "Two skills are both named '$name': ${sources[count-1]} and $source" >&2
            exit 1
        fi
        names+=("$name")
        sources+=("$source")
    done < <(
        find "$skills_root" -type f -name SKILL.md | while IFS= read -r file; do
            dir="$(dirname "$file")"
            printf '%s\t%s\n' "$(basename "$dir")" "$dir"
        done | LC_ALL=C sort
    )
fi

# Prints the source a skill name should link to, or nothing.
wanted_source() {
    local i
    for i in "${!names[@]}"; do
        if [ "${names[i]}" = "$1" ]; then printf '%s' "${sources[i]}"; return; fi
    done
}

if [ ! -d "$dest" ]; then
    if [ "$uninstall" -eq 1 ]; then echo "Nothing to remove."; exit 0; fi
    if [ "$dry_run" -eq 1 ]; then echo "would create $dest"; else mkdir -p "$dest"; fi
fi

# Remove our own links that are no longer wanted.
removed=0
stale=" "
if [ -d "$dest" ]; then
    for link in "$dest"/* "$dest"/.[!.]*; do
        [ -L "$link" ] || continue
        target="$(readlink "$link")"
        case "$target" in "$skills_root"/*) ;; *) continue ;; esac
        name="$(basename "$link")"
        [ "$(wanted_source "$name")" = "$target" ] && continue
        stale="$stale$name "

        if [ "$dry_run" -eq 1 ]; then
            echo "would remove  $name"
        else
            # rm without -r deletes only the link, never the skill it points at.
            rm "$link"
            echo "removed  $name"
        fi
        removed=$((removed + 1))
    done
fi

linked=0
current=0
skipped=0
for i in "${!names[@]}"; do
    name="${names[i]}"
    source="${sources[i]}"
    link="$dest/$name"
    # In a dry run a stale link is still there, but it would have been removed.
    if { [ -e "$link" ] || [ -L "$link" ]; } && [[ "$stale" != *" $name "* ]]; then
        if [ -L "$link" ] && [ "$(readlink "$link")" = "$source" ]; then
            current=$((current + 1))
        else
            echo "warning: skipped '$name': $link already exists and isn't ours." >&2
            skipped=$((skipped + 1))
        fi
        continue
    fi

    if [ "$dry_run" -eq 1 ]; then
        echo "would link  $name -> $source"
    else
        ln -s "$source" "$link"
        echo "linked   $name"
    fi
    linked=$((linked + 1))
done

echo "Done: $linked linked, $current already linked, $removed removed, $skipped skipped."
