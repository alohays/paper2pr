#!/bin/bash
# Regression test for the private companion: nothing private reaches the
# public remote, nothing private is lost when public main drops it, and notes
# written on one machine are not overwritten from the other.
#
# Runs the real scripts and hooks against throwaway repositories: a "public"
# and a "public-private" bare remote, and two clones standing in for two Macs.
#
# Usage: bash scripts/test_private.sh

set -u

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(cd "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$tmp"' EXIT
export GIT_CONFIG_GLOBAL="$tmp/gitconfig" GIT_CONFIG_NOSYSTEM=1
git config --global user.name Test
git config --global user.email test@example.com
git config --global init.defaultBranch main
git config --global advice.detachedHead false

fail=0
ok() { echo "  ok    $1"; }
bad() { echo "  FAIL  $1"; [ ! -s "$tmp/out" ] || sed 's/^/        /' "$tmp/out"; fail=1; }
passes() { local what="$1"; shift; if "$@" >"$tmp/out" 2>&1; then ok "$what"; else bad "$what"; fi; }
refuses() { local what="$1"; shift; if "$@" >"$tmp/out" 2>&1; then bad "$what"; else ok "$what"; fi; }

# ---- two remotes, the public one still tracking a record ----
git init -q --bare "$tmp/public.git"
git init -q --bare "$tmp/public-private.git"
mkdir -p "$tmp/seed/Quarto/papers" "$tmp/seed/quality_reports/plans"
cd "$tmp/seed"
cp -R "$REPO_ROOT/scripts" .
rm -rf scripts/__pycache__
cp "$REPO_ROOT/.gitignore" "$REPO_ROOT/.gitattributes" .
echo papers > Quarto/_genres.txt
printf -- '---\ntitle: A\n---\n\n## One\n\nBody.\n\n## Two\n\nMore.\n' > Quarto/papers/A.qmd
echo "old public record" > quality_reports/plans/old.md
git init -q .
git add -A
git add -f quality_reports
git commit -q -m seed
git push -q "$tmp/public.git" main
mkdir -p .speaker-notes/papers Quarto/_script
echo "script" > Quarto/_script/A.md
echo "{}" > .speaker-notes/keep.json
git add -f .speaker-notes Quarto/_script
git commit -q -m "private seed"
git push -q "$tmp/public-private.git" main

git clone -q "$tmp/public.git" "$tmp/mac1" 2>/dev/null
cd "$tmp/mac1"
git rm -r -q quality_reports
git commit -q -m "move the records out"
git push -q origin main

mkdir -p "$tmp/vault/papers"

echo "1. Setup links the private paths and installs the hooks"
passes "setup runs" bash scripts/private.sh setup --notes-dir "$tmp/vault"
for link in quality_reports .speaker-notes Quarto/_script; do
  if [ -L "$link" ]; then ok "$link is a link"; else bad "$link is not a link"; fi
done
if [ -z "$(git status --porcelain)" ]; then ok "the links stay invisible to git"; else
  git status --porcelain >"$tmp/out"; bad "git status is not clean"; fi
passes "setup can run again" bash scripts/private.sh setup

echo "2. A commit refuses private paths and keeps the notes out"
echo plan > quality_reports/plans/new.md
printf -- '---\ntitle: A\n---\n\n## One\n\nBody.\n\n::: {.notes}\nfirst note\n:::\n\n## Two\n\nMore.\n' > Quarto/papers/A.qmd
printf 'edited\n' >> Quarto/papers/A.qmd
mkdir private && echo x > private/x.md
git add -f private/x.md
refuses "a file under private/ cannot be committed" git commit -q -m leak
git rm -q --cached private/x.md
rm -r private
git add Quarto/papers/A.qmd
passes "the deck commits" git commit -q -m "edit A"
if git show HEAD:Quarto/papers/A.qmd | grep -q "first note"; then bad "the note is in the commit"; else
  ok "the note is not in the commit"; fi
if grep -q "first note" "$tmp/vault/papers/A.json"; then ok "the commit backed the note up"; else
  bad "the commit did not back the note up"; fi

echo "3. A push refuses anything private, however it got into the commits"
passes "an ordinary push passes" git push -q origin main
leak() { # leak <path> <content>: a commit made with every local gate bypassed
  mkdir -p "$(dirname "$1")"
  printf '%s\n' "$2" > "$1"
  git -c filter.strip-speaker-notes.clean=cat add -f "$1"
  git commit -q --no-verify -m "leak $1"
}
git switch -q -c leak-record
rm quality_reports
leak quality_reports/plans/secret.md "secret"
refuses "a record is refused" git push -q origin leak-record
git rm -r -q quality_reports
git commit -q --no-verify -m "remove it again"
refuses "a record removed by a later commit is still refused" git push -q origin leak-record
git switch -q main
git switch -q -c leak-note
leak Quarto/papers/B.qmd "$(printf '## B\n\n::: notes\nsecret\n:::')"
refuses "a deck with notes is refused" git push -q origin leak-note
git switch -q -f main   # the raw commit leaves a dirty-looking deck behind
git switch -q -c wip/talk
echo "## Draft" > Quarto/papers/draft.qmd
git add Quarto/papers/draft.qmd
git commit -q -m "draft"
refuses "a wip branch is refused" git push -q origin wip/talk
passes "the private remote takes the wip branch by default" git push -q
git switch -q main

echo "4. Sync saves records and notes, and keeps what public main deleted"
passes "sync runs" bash scripts/private.sh sync
show() { git -C "$tmp/public-private.git" show "main:$1" 2>/dev/null; }
if [ "$(show quality_reports/plans/old.md)" = "old public record" ]; then
  ok "the record public main deleted survives"; else bad "the merge deleted the old record"; fi
if [ "$(show quality_reports/plans/new.md)" = plan ]; then ok "the new record is saved"; else bad "new record missing"; fi
if show .speaker-notes/papers/A.json | grep -q "first note"; then ok "the notes are saved"; else bad "notes missing"; fi
if show Quarto/papers/A.qmd | grep -q edited; then ok "the public deck edit arrived"; else bad "public edit missing"; fi
if git for-each-ref --format='%(refname)' refs/remotes/private | grep -qv /wip/; then
  bad "private main was fetched into the public clone"; else ok "private main stays out of the public clone"; fi

echo "5. A clone of the private repository alone has the deck and its notes"
git clone -q "$tmp/public-private.git" "$tmp/borrowed" 2>/dev/null
if (cd "$tmp/borrowed" && python3 scripts/backup_notes.py restore A) >"$tmp/out" 2>&1 \
   && cmp -s "$tmp/borrowed/Quarto/papers/A.qmd" "$tmp/mac1/Quarto/papers/A.qmd"; then
  ok "the deck is restored byte for byte"; else bad "restore in a private clone"; fi

echo "6. A second machine gets the notes, and neither overwrites the other"
git clone -q "$tmp/public.git" "$tmp/mac2" 2>/dev/null
cd "$tmp/mac2"
passes "setup on the second machine" bash scripts/private.sh setup --notes-dir "$tmp/vault"
passes "restore there" python3 scripts/backup_notes.py restore
note_edit() { sed -i.bak "s/$2/$3/" "$1/Quarto/papers/A.qmd" && rm "$1/Quarto/papers/A.qmd.bak"; }
note_edit "$tmp/mac2" "first note" "second note"
passes "an edit there is backed up" python3 scripts/backup_notes.py backup A
cd "$tmp/mac1"
passes "the first machine picks it up" python3 scripts/backup_notes.py restore A
if grep -q "second note" Quarto/papers/A.qmd; then ok "its deck has the newer note"; else bad "still the old note"; fi
note_edit "$tmp/mac1" "second note" "note from mac1"
note_edit "$tmp/mac2" "second note" "note from mac2"
(cd "$tmp/mac2" && python3 scripts/backup_notes.py backup A >/dev/null)
refuses "a backup over the other machine's edit" python3 scripts/backup_notes.py backup A
refuses "a restore over this machine's edit" python3 scripts/backup_notes.py restore A
if grep -q "note from mac1" Quarto/papers/A.qmd && grep -q "note from mac2" "$tmp/vault/papers/A.json"; then
  ok "both versions are still there"; else bad "one version was overwritten"; fi
passes "--force settles it" python3 scripts/backup_notes.py backup A --force

echo "7. A pull that rewrites a deck puts its notes back, or says so"
cd "$tmp/mac2"
python3 scripts/backup_notes.py restore A --force >/dev/null
(cd "$tmp/mac1" && printf 'another line\n' >> Quarto/papers/A.qmd \
  && git commit -q -am "edit A again" >/dev/null && git push -q origin main)
git pull -q >"$tmp/out" 2>&1
if grep -q "note from mac1" Quarto/papers/A.qmd && grep -q "another line" Quarto/papers/A.qmd; then
  ok "the pulled deck has its notes"; else bad "the notes are gone after the pull"; fi
note_edit "$tmp/mac2" "note from mac1" "unsaved note"
(cd "$tmp/mac1" && printf 'third line\n' >> Quarto/papers/A.qmd \
  && git commit -q -am "edit A once more" >/dev/null && git push -q origin main)
refuses "a pull does not overwrite a note that was never backed up" git pull -q
if grep -q "unsaved note" Quarto/papers/A.qmd; then ok "that note is still there"; else bad "the note was lost"; fi
python3 scripts/backup_notes.py restore A --force >/dev/null
rm Quarto/papers/A.qmd
git checkout -q -- Quarto/papers/A.qmd >/dev/null 2>&1
git pull -q >/dev/null 2>&1
rm Quarto/papers/A.qmd
sed -i.bak 's/"stripped_sha1": "/"stripped_sha1": "0/' "$tmp/vault/papers/A.json"
git checkout -q -- Quarto/papers/A.qmd >"$tmp/out" 2>&1
if grep -q "not touched" "$tmp/out"; then
  ok "a backup for other slides is not forced in"; else bad "no message about the mismatch"; fi
mv "$tmp/vault/papers/A.json.bak" "$tmp/vault/papers/A.json"

echo "8. A new worktree is linked without being asked"
git worktree add -q "$tmp/wt" -b feature >"$tmp/out" 2>&1
if [ -L "$tmp/wt/quality_reports" ] && grep -q "note from mac1" "$tmp/wt/Quarto/papers/A.qmd"; then
  ok "records linked, notes restored"; else bad "the worktree is bare"; fi

echo
if [ "$fail" -eq 0 ]; then echo PASS; else echo FAIL; fi
exit "$fail"
