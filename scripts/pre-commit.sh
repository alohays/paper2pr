#!/bin/bash
# The pre-commit hook this repo installs (scripts/setup-git-filters.sh copies
# it to .git/hooks/pre-commit). It is a thin wrapper on purpose: each gate
# stays a script you can run, read and test on its own.
#
#   check-notes-pre-commit.sh   no speaker notes in the staged blob, and the
#                               clean filter is actually configured; no path
#                               that belongs in the private companion
#   check-korean-pre-commit.sh  no Hangul beyond the deck's declared allowance
set -u

root="$(git rev-parse --show-toplevel)" || exit 1

bash "$root/scripts/check-notes-pre-commit.sh" || exit 1
bash "$root/scripts/check-korean-pre-commit.sh" || exit 1

# The commit is good. Save the notes of the decks in it: the commit itself
# carries none, and the working file is the only other copy. A refused backup
# is printed and does not stop the commit.
git diff --cached --name-only --diff-filter=ACM -- 'Quarto/[a-z]*/*.qmd' | while IFS= read -r deck; do
  python3 "$root/scripts/backup_notes.py" backup "$root/$deck" --quiet || true
done
exit 0
