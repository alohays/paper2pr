#!/bin/bash
# Pre-push hook: keep private material out of the public repository.
#
# Looks at every commit the public remote does not have yet, not only the
# last one: a file added and removed again is still published by the push.
# Refuses records, notes backups, presenter scripts, a deck with its notes
# still in it, and wip/ branches. Pushes to the private remote pass.
#
# Installed as a full copy by scripts/setup-git-filters.sh, so it also guards
# branches that predate this file.
set -u

remote="$1" url="$2"
case "${url%.git}" in *-private) exit 0 ;; esac
git remote | grep -qx -- "$remote" || remote=origin

private_paths=(quality_reports .speaker-notes Quarto/_script private)
notes_re='^[[:space:]]*(:{3,}[[:space:]]*(\{[^}]*\.notes([^[:alnum:]_-].*)?\}|notes[[:space:]]*)$|data-notes:)'
fail=0

while read -r _ local_sha remote_ref _; do
  [[ "$local_sha" =~ ^0+$ ]] && continue
  if [[ "$remote_ref" == refs/heads/wip/* ]]; then
    echo "pre-push: ${remote_ref#refs/heads/} is unfinished work. Push it to the private remote:" >&2
    echo "  git push private ${remote_ref#refs/heads/}" >&2
    fail=1
  fi
  files="$(git log -m --format= --name-only --diff-filter=AMR "$local_sha" --not --remotes="$remote" \
             -- "${private_paths[@]}" | sort -u)"
  if [ -n "$files" ]; then
    echo "pre-push: these files are private and would be published:" >&2
    printf '%s\n' "$files" | sed 's/^/  /' >&2
    fail=1
  fi
  while read -r sha; do
    while IFS= read -r qmd; do
      [ -n "$qmd" ] || continue
      if git show "$sha:$qmd" 2>/dev/null | grep -qE "$notes_re"; then
        echo "pre-push: $qmd carries speaker notes in commit ${sha:0:8}" >&2
        fail=1
      fi
    done < <(git diff-tree --root -m -r --no-commit-id --name-only --diff-filter=AMR "$sha" \
               -- 'Quarto/papers/*.qmd' 'Quarto/talks/*.qmd' 'Quarto/lectures/*.qmd' | sort -u)
  done < <(git rev-list "$local_sha" --not --remotes="$remote")
done

[ "$fail" -eq 0 ] || echo "Nothing was pushed. See Private Companion in AGENTS.md." >&2
exit "$fail"
