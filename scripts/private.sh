#!/bin/bash
# The private companion of this repository.
#
# Public main carries finished decks only. Speaker notes, presenter scripts,
# plans, reviews and session logs go to a second, private repository named
# <origin>-private, checked out at .private/ in the main checkout. Its main is
# the public main plus those paths, so a clone of it alone can present every
# deck with its notes (scripts/present.sh).
#
# .private/ is a separate clone, not a branch of this one: no object here
# holds a note or a record, so no push from here can publish one. The working
# paths are symlinks into it, made in every worktree by the post-checkout hook.
#
# Usage:
#   bash scripts/private.sh setup [--notes-dir DIR]   # once per machine
#   bash scripts/private.sh sync [-m MESSAGE]         # save, exchange, push
#   bash scripts/private.sh status
#   bash scripts/private.sh link                      # repair this worktree's links
#
# --notes-dir keeps the working notes somewhere else (a synced vault); sync
# then copies them into the private repository.
set -euo pipefail

PRIVATE_PATHS=(quality_reports .speaker-notes Quarto/_script private)

die() { echo "error: $*" >&2; exit 1; }

root="$(git rev-parse --show-toplevel)"
main="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
P="$main/.private"
pgit() { git -C "$P" "$@"; }

origin="$(git remote get-url origin 2>/dev/null || true)"
case "${origin%.git}" in
  *-private) die "this clone is the private edition; run scripts/private.sh in the public one" ;;
esac

need_companion() {
  [ -d "$P/.git" ] || die "no private checkout at $P; run: bash scripts/private.sh setup"
}

notes_dir() { git config paper2pr.notesDir || echo "$P/.speaker-notes"; }

link_path() {
  local name="$1" target="$2" path="$root/$1"
  if [ ! -d "$target" ]; then
    echo "  $name: $target does not exist"
  elif [ -L "$path" ]; then
    [ "$(readlink "$path")" = "$target" ] || ln -sfn "$target" "$path"
  elif [ -n "$(git -C "$root" ls-files -- "$name" | head -1)" ]; then
    echo "  $name: still tracked by this branch, left alone (merge main to move it)"
  else
    rmdir "$path" 2>/dev/null || true
    if [ -e "$path" ]; then
      echo "  $name: holds local files. Move them into $target, then run: bash scripts/private.sh link"
    else
      mkdir -p "$(dirname "$path")"
      ln -s "$target" "$path"
    fi
  fi
}

cmd_link() {
  need_companion
  link_path quality_reports "$P/quality_reports"
  link_path Quarto/_script "$P/Quarto/_script"
  link_path .speaker-notes "$(notes_dir)"
}

cmd_setup() {
  if [ "${1:-}" = --notes-dir ]; then
    [ -d "${2:-}" ] || die "--notes-dir needs an existing directory"
    git config paper2pr.notesDir "$(cd "$2" && pwd)"
  elif [ $# -ne 0 ]; then
    die "usage: private.sh setup [--notes-dir DIR]"
  fi
  [ -n "$origin" ] || die "this clone has no origin remote"
  local url="${origin%.git}-private.git"
  [ -d "$P/.git" ] || git clone "$url" "$P"
  pgit remote get-url public >/dev/null 2>&1 || pgit remote add public "$origin"
  pgit remote set-url --push public DISABLED-public-repo-is-fetch-only

  # Unfinished decks are branches of this clone, pushed to the private remote.
  # Only wip/* is fetched back: private main must never enter this clone.
  git remote get-url private >/dev/null 2>&1 || git remote add private "$url"
  git config --replace-all remote.private.fetch '+refs/heads/wip/*:refs/remotes/private/wip/*'
  git config remote.private.tagOpt --no-tags
  git config remote.pushDefault private
  git config branch.main.pushRemote origin
  git config remote.origin.gh-resolved base

  bash "$root/scripts/setup-git-filters.sh"
  cmd_link
  echo "Private checkout ready at $P"
}

copy_notes() {
  local from; from="$(notes_dir)"
  [ "$from" != "$P/.speaker-notes" ] || return 0
  [ -d "$from" ] || die "the notes directory $from is missing"
  mkdir -p "$P/.speaker-notes"
  # --update: a synced folder can lag behind what the other machine already
  # pushed, and an old copy must not replace a newer one.
  rsync -a --update --exclude .DS_Store "$from/" "$P/.speaker-notes/"
}

stage_private() {
  local p found=()
  for p in "${PRIVATE_PATHS[@]}"; do [ ! -e "$P/$p" ] || found+=("$p"); done
  [ "${#found[@]}" -eq 0 ] || pgit add -A -f -- "${found[@]}" ':(exclude,glob)**/.DS_Store'
}

# Bring public main in. The private paths are always kept from the private
# side: public main deleted its records when they moved here, and that
# deletion must not arrive with the merge.
merge_public() {
  pgit fetch -q public main
  pgit merge-base --is-ancestor public/main HEAD && return 0
  pgit merge -q --no-ff --no-commit public/main >/dev/null 2>&1 || true
  local p
  for p in "${PRIVATE_PATHS[@]}"; do
    [ -z "$(pgit ls-tree HEAD -- "$p")" ] || pgit checkout -q HEAD -- "$p"
  done
  if [ -n "$(pgit ls-files -u)" ]; then
    pgit ls-files -u | cut -f2 | sort -u >&2
    pgit merge --abort
    die "public main conflicts with edits made on private main. Deck edits belong in the public checkout"
  fi
  pgit commit -q -m "Merge public main $(pgit rev-parse --short public/main)"
}

cmd_sync() {
  local message="chore(private): sync notes and records"
  if [ "${1:-}" = -m ]; then message="${2:?-m needs a message}"; fi
  need_companion
  [ "$(pgit symbolic-ref --short HEAD)" = main ] || die "$P is not on main"
  (cd "$main" && python3 scripts/backup_notes.py backup --quiet) \
    || echo "warning: some notes were not backed up (see above)" >&2
  copy_notes
  stage_private
  pgit diff --cached --quiet || pgit commit -q -m "$message"
  pgit fetch -q origin main
  if ! pgit merge -q --no-edit origin/main; then
    pgit merge --abort
    die "both machines changed the same record. Merge origin/main by hand in $P"
  fi
  merge_public
  pgit push -q origin main
  cmd_status
}

cmd_status() {
  need_companion
  local from dirty
  dirty="$(pgit status --porcelain | wc -l | tr -d ' ')"
  echo "private main:  $(pgit log -1 --format='%h %s')"
  echo "  unsaved files: $dirty, unpushed commits: $(pgit rev-list --count origin/main..HEAD)"
  echo "  public main commits not in it yet: $(pgit rev-list --count HEAD..public/main 2>/dev/null || echo unknown)"
  local drift
  drift="$(pgit diff --name-only "$(pgit merge-base public/main HEAD)" HEAD -- . "${PRIVATE_PATHS[@]/#/:(exclude)}")"
  [ -z "$drift" ] || printf '  changed here but not public (move to a branch of the public checkout):\n%s\n' "$drift"
  from="$(notes_dir)"
  if [ "$from" != "$P/.speaker-notes" ]; then
    drift="$(diff -rq -x .DS_Store "$from" "$P/.speaker-notes" || true)"
    echo "notes:         $from"
    [ -z "$drift" ] && echo "  same as the private copy" || printf '  differ from the private copy:\n%s\n' "$drift"
  fi
  git for-each-ref --format='%(refname:short)' refs/heads/wip | while read -r b; do
    if [ "$(git rev-parse "$b")" = "$(git rev-parse -q --verify "refs/remotes/private/$b" || true)" ]; then
      echo "$b: pushed"
    else
      echo "$b: not pushed (git push private $b)"
    fi
  done
}

case "${1:-}" in
  setup|link|sync|status) c="cmd_$1"; shift; "$c" "$@" ;;
  *) die "usage: bash scripts/private.sh setup|sync|status|link" ;;
esac
