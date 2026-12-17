#!/bin/bash
# Open a deck with its speaker notes: restore the notes, render, open.
#
# Works in any checkout that has the notes, including a bare clone of the
# private edition on a borrowed machine. Press S in the deck for the notes.
#
# Usage: bash scripts/present.sh <deck> [--no-open]
set -euo pipefail

cd "$(dirname "$0")/.."
deck="${1:?usage: bash scripts/present.sh <deck> [--no-open]}"
qmd="$(python3 scripts/deckpath.py "$deck" --relative)"
genre="$(python3 scripts/deckpath.py "$deck" --field genre)"
name="$(basename "$qmd" .qmd)"
notes=".speaker-notes/$genre/$name.json"

# On a wip/ branch of a private clone the notes sit on its main.
if [ ! -f "$notes" ] && git cat-file -e "origin/main:$notes" 2>/dev/null; then
  git restore --source=origin/main --worktree -- "$notes"
fi
if [ -f "$notes" ]; then
  python3 scripts/backup_notes.py restore "$genre/$name"
else
  echo "No notes found for $name; rendering without them."
fi

quarto render "$qmd"
html="${qmd%.qmd}.html"
echo "$html: $(grep -c '<aside class="notes">' "$html" || true) slides with notes"
if [ "${2:-}" != --no-open ]; then
  if command -v open >/dev/null; then open "$html"; else xdg-open "$html"; fi
fi
