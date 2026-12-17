#!/bin/bash
# post-checkout and post-merge hook: make a fresh worktree usable and put the
# speaker notes back.
#
# A checkout or a pull that changes a deck writes the stripped version to
# disk, so the notes vanish from the working file without any message. They
# are put back only when the backup fits that exact deck; otherwise the deck
# is named and left to a person. Never fails the git command that ran it.
#
# Uses the main checkout's scripts, so branches that predate them work too.
main="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
root="$(git rev-parse --show-toplevel)"
[ -d "$main/.private/.git" ] && [ -f "$main/scripts/private.sh" ] || exit 0
bash "$main/scripts/private.sh" link
if grep -q -- --exact "$root/scripts/backup_notes.py" 2>/dev/null; then
  python3 "$root/scripts/backup_notes.py" restore --exact --quiet
fi
exit 0
