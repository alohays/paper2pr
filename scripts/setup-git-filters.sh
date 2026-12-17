#!/bin/bash
# One-time setup of the local Git configuration. Run after cloning:
#   bash scripts/setup-git-filters.sh
#
# Installs the speaker-note clean filter and the hooks. Works from a linked
# worktree too: the settings and hooks are shared by every worktree.
set -euo pipefail

cd "$(dirname "$0")/.."

# A failing clean filter normally falls back to storing the raw file, notes
# included. Set `required` first so even an interrupted setup refuses instead.
git config filter.strip-speaker-notes.required true
git config filter.strip-speaker-notes.clean 'python3 scripts/strip_qmd_notes.py'
git config filter.strip-speaker-notes.smudge cat
echo "Speaker-note filter configured."

install_hook() {
  local source="scripts/$1" hook backup
  hook="$(git rev-parse --git-path "hooks/$2")"
  mkdir -p "$(dirname "$hook")"
  if cmp -s "$source" "$hook" && [ -x "$hook" ]; then
    return 0
  fi
  # Never overwrite someone else's hook without leaving them a copy.
  if [ -e "$hook" ]; then
    backup="$hook.replaced-$(date +%Y%m%d%H%M%S)"
    cp -p "$hook" "$backup"
    echo "Saved the previous $2 hook at $backup"
  fi
  rm -f "$hook"
  cp "$source" "$hook"
  chmod 755 "$hook"
  echo "Installed the $2 hook."
}
install_hook pre-commit.sh pre-commit        # no notes, records or stray Korean in a commit
install_hook pre-push.sh pre-push            # nothing private in a push to the public remote
install_hook post-checkout.sh post-checkout  # private links and notes back after a checkout
install_hook post-checkout.sh post-merge     # ... and after a pull

echo "Done. With access to the private companion, continue with: bash scripts/private.sh setup"
