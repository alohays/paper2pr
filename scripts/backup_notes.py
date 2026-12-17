#!/usr/bin/env python3
"""Backup and restore speaker notes for QMD files.

Speaker notes live in the working directory but are stripped by git clean
filters. This script backs them up to .speaker-notes/ (gitignored, and a
link to the private checkout or a synced folder; see scripts/private.sh) so
they can be restored after git checkout or on a new machine.

The backup is shared by every checkout and both machines, so each checkout
remembers which version it last read or wrote. When only one side changed,
backup and restore carry the newer version over. When both did, they stop and
say so instead of overwriting notes written elsewhere.

Notes live in two places (see scripts/strip_qmd_notes.py), and both are
backed up: `::: {.notes}` divs in the body, and the `data-notes:` block
under `title-slide-attributes:` that carries the title slide's notes.

Restore is exact when the qmd has not changed since the backup: the backup
records where each block sat in the *stripped* text (which is what a
checkout puts in the working tree), so re-inserting reproduces the original
byte for byte. That precision exists for lecture decks, where notes for
shared include slides sit after an `{{< include >}}` line with no heading of
their own -- a restore keyed on "nearest preceding heading" (the old backup
format) dropped every note of a heading-less stretch onto one wrong slide.
If the qmd HAS changed since the backup, restore falls back to anchoring
each note to the line it originally followed, and says so.

Old list-format backups still restore through the original heading-keyed
path.

Usage:
    python3 scripts/backup_notes.py backup DreamZero
    python3 scripts/backup_notes.py restore DreamZero
    python3 scripts/backup_notes.py backup              # all QMD files
    python3 scripts/backup_notes.py restore              # all backed-up files

    --force   backup: replace a backup that changed elsewhere
              restore: replace the deck's own notes with the backup
    --exact   restore only where the backup fits the deck byte for byte
    --quiet   print only what needs attention
"""

import argparse
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import deckpath  # noqa: E402
import strip_qmd_notes  # noqa: E402

REPO_ROOT = Path(__file__).resolve().parent.parent
QUARTO_DIR = REPO_ROOT / "Quarto"
NOTES_DIR = REPO_ROOT / ".speaker-notes"

# Which lines the clean filter removes is decided by
# strip_qmd_notes.find_note_divs, not by a second copy of the pattern here:
# the two disagreeing is exactly how five of pandoc's six notes spellings
# reached git. A backup records the block's lines verbatim, opening and
# closing fence included, so a restore reproduces whatever the author wrote.
DATA_NOTES_RE = re.compile(r'^(\s*)data-notes:')
BACKUP_FORMAT = 3


def _sha1(text: str) -> str:
    return hashlib.sha1(text.encode("utf-8")).hexdigest()


def _seen_path():
    """Where this checkout remembers the backup versions it has read. Inside
    the git dir, so every worktree keeps its own and nothing can commit it."""
    r = subprocess.run(["git", "rev-parse", "--git-path", "paper2pr-notes.json"],
                       cwd=REPO_ROOT, capture_output=True, text=True)
    return REPO_ROOT / r.stdout.strip() if r.returncode == 0 else None


def _load_seen() -> dict:
    path = _seen_path()
    if path is None or not path.exists():
        return {}
    return json.loads(path.read_text(encoding="utf-8"))


def _remember(slug: str, backup_text: str) -> None:
    path = _seen_path()
    seen = _load_seen()
    if path is None or seen.get(slug) == _sha1(backup_text):
        return
    seen[slug] = _sha1(backup_text)
    path.write_text(json.dumps(seen, indent=2, sort_keys=True), encoding="utf-8")


def _mark_clean(qmd_path: Path) -> None:
    """Tell git that the working file, notes and all, is the committed deck.

    Git compares file sizes before it runs the clean filter, so a deck whose
    notes were just written counts as locally modified and blocks the next
    pull. Re-adding it refreshes the recorded size. Only when the slides are
    unchanged: this must never stage anyone's edit. A note that was not backed
    up is never marked, so git keeps refusing to overwrite it."""
    path = str(qmd_path)
    run = lambda *a: subprocess.run(["git", *a, "--", path], cwd=REPO_ROOT,
                                    capture_output=True).returncode
    if run("ls-files", "--error-unmatch") == 0 and run("diff", "--quiet") == 0:
        run("add")


def resolve(name: str) -> deckpath.Deck:
    """Find a deck by bare name, genre/name, or qmd path."""
    try:
        return deckpath.find(name)
    except (deckpath.DeckNotFound, deckpath.AmbiguousDeck) as e:
        sys.exit(f"Error: {e}")


def find_qmd(name: str) -> Path:
    """Find QMD file by deck name."""
    path = resolve(name).qmd
    if not path.exists():
        sys.exit(f"Error: {path} not found")
    return path


def _anchor(lines: list, start: int) -> tuple[str, int]:
    """The nearest non-blank line before line index `start`, and which
    occurrence of that exact line it is (1-based, from the top). The
    fallback restore re-finds the note's place by this pair, which works
    for include-slide notes exactly as well as for headed slides."""
    for i in range(start - 1, -1, -1):
        if lines[i].strip():
            return lines[i], lines[: i + 1].count(lines[i])
    return "", 1


def extract(content: str) -> tuple[str, list[dict], list[dict]]:
    """Take the notes out the same way the clean filter does, remembering
    where each block sat. Returns (stripped, title_notes, div_notes):
    div_notes offsets index into the div-stripped text (title notes still
    in place); title_notes line indices index into the fully stripped
    text's line list. Restore inverts in the opposite order."""
    lines_in = content.split("\n")
    div_notes = []
    removed = 0
    for start, end in strip_qmd_notes.find_note_divs(content):
        anchor, ordinal = _anchor(lines_in, start)
        div_notes.append({
            "anchor": anchor,
            "anchor_ordinal": ordinal,
            # Index into the div-stripped line list where the block sat.
            "at_line": start - removed,
            # The block verbatim, both fences included: restoring these
            # reproduces the file byte for byte whichever spelling was used.
            "lines": lines_in[start:end + 1],
            # The note text alone, for anything that reads a backup by eye.
            "content": "\n".join(lines_in[start + 1:end]),
        })
        removed += end - start + 1
    stripped1 = strip_qmd_notes.strip_note_divs(content)

    # Mirror strip_qmd_notes.strip_title_slide_notes line by line, keeping
    # what it drops and where (index into the output line list).
    lines = stripped1.split("\n")
    out = []
    title_notes = []
    i = 0
    while i < len(lines):
        m = DATA_NOTES_RE.match(lines[i])
        if not m:
            out.append(lines[i])
            i += 1
            continue
        indent = len(m.group(1))
        start = i
        i += 1
        while i < len(lines):
            line = lines[i]
            if line.strip() and len(line) - len(line.lstrip()) <= indent:
                break
            i += 1
        title_notes.append({"at_line": len(out), "lines": lines[start:i]})
    stripped2 = "\n".join(out)

    # The whole design rests on this mirroring the filter exactly.
    assert stripped2 == strip_qmd_notes.strip_notes(content), \
        "backup_notes.extract disagrees with strip_qmd_notes.strip_notes"
    return stripped2, title_notes, div_notes


def _payload(qmd_path: Path, content: str):
    """The backup text this deck would write, or None when it has no notes."""
    stripped, title_notes, div_notes = extract(content)
    if not div_notes and not title_notes:
        return None
    return json.dumps({
        "format": BACKUP_FORMAT,
        "qmd": str(qmd_path.relative_to(REPO_ROOT)),
        "stripped_sha1": _sha1(stripped),
        "original_sha1": _sha1(content),
        "title_notes": title_notes,
        "notes": div_notes,
    }, ensure_ascii=False, indent=2)


def backup(name: str, force: bool = False, quiet: bool = False) -> bool:
    """Backup notes from QMD to .speaker-notes/. False when refused."""
    deck = resolve(name)
    qmd_path = find_qmd(name)
    payload = _payload(qmd_path, qmd_path.read_text(encoding="utf-8"))
    if payload is None:
        if not quiet:
            print(f"No notes found in {qmd_path.name}")
        return True

    # Backups are genre-scoped like everything else a deck owns, so a lecture
    # and a paper review can share a name without overwriting each other.
    out_path = deck.notes_json
    if out_path.exists():
        current = out_path.read_text(encoding="utf-8")
        if current == payload:
            _remember(deck.slug, current)
            _mark_clean(qmd_path)
            if not quiet:
                print(f"{qmd_path.name}: backup is already up to date")
            return True
        if not force and _load_seen().get(deck.slug) != _sha1(current):
            print(f"{qmd_path.name}: NOT backed up. The backup changed since this "
                  f"checkout last read it, probably on another machine.\n"
                  f"  Keep the backup: backup_notes.py restore {deck.slug} --force\n"
                  f"  Keep this deck:  backup_notes.py backup {deck.slug} --force")
            return False
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(payload, encoding="utf-8")
    _remember(deck.slug, payload)
    _mark_clean(qmd_path)
    data = json.loads(payload)
    extra = " + title-slide notes" if data["title_notes"] else ""
    print(f"Backed up {len(data['notes'])} notes{extra} to {out_path}")
    return True


def _note_lines(note: dict) -> list:
    """The block a backup entry restores. Format 3 carries it verbatim;
    an older entry only has the note text, so the canonical fences are put
    back around it."""
    if note.get("lines"):
        return list(note["lines"])
    return ["::: {.notes}"] + note["content"].split("\n") + [":::"]


def _reinsert_exact(stripped: str, data: dict) -> str:
    """Invert extract() on a byte-identical stripped file."""
    lines = stripped.split("\n")
    added = 0
    for block in data.get("title_notes") or []:
        at = block["at_line"] + added
        lines[at:at] = block["lines"]
        added += len(block["lines"])
    notes = data["notes"]
    if notes and "at_line" not in notes[0]:
        # Format 2: offsets into the stripped text, one "\n" per block.
        text = "\n".join(lines)
        for note in sorted(notes, key=lambda n: n["stripped_offset"],
                           reverse=True):
            off = note["stripped_offset"]
            text = (text[:off] + "\n::: {.notes}\n" + note["content"]
                    + "\n:::\n" + text[off + 1:])
        return text
    # Bottom-up, so an insertion cannot shift the line index of the next.
    for note in sorted(notes, key=lambda n: n["at_line"], reverse=True):
        at = note["at_line"]
        lines[at:at] = _note_lines(note)
    return "\n".join(lines)


def _find_anchor(lines: list, anchor: str, ordinal: int):
    seen = 0
    for i, line in enumerate(lines):
        if line == anchor:
            seen += 1
            if seen == ordinal:
                return i
    return None


def _restore_by_anchor(qmd_path: Path, content: str, data: dict) -> bool:
    """Best-effort restore into a file that changed since the backup: each
    note goes back after the line it originally followed. Spacing may gain
    a blank line; placement stays per-slide."""
    lines = content.split("\n")
    restored = 0
    skipped = 0
    # Bottom-up, so inserted note text cannot shift or shadow the anchors
    # of notes above it.
    for note in reversed(data["notes"]):
        idx = _find_anchor(lines, note["anchor"],
                           note.get("anchor_ordinal", 1))
        if idx is None:
            print(f"  Warning: anchor line not found, skipping note after: "
                  f"{note['anchor'][:50]!r}")
            skipped += 1
            continue
        lines[idx + 1:idx + 1] = [""] + _note_lines(note)
        restored += 1
    for block in data.get("title_notes") or []:
        at = None
        for i, line in enumerate(lines):
            if re.match(r'^\s*title-slide-attributes:\s*$', line):
                at = i + 1
                break
        if at is None:
            print("  Warning: no title-slide-attributes: line; "
                  "skipping the title-slide notes")
            skipped += 1
        else:
            lines[at:at] = block["lines"]
            restored += 1
    qmd_path.write_text("\n".join(lines), encoding="utf-8")
    tail = f", {skipped} skipped" if skipped else ""
    print(f"Restored {restored} note block(s) to {qmd_path.name} "
          f"(anchored{tail})")
    return skipped == 0


def _restore_v1(qmd_path: Path, content: str, notes: list) -> bool:
    """The original heading-keyed restore, kept for old list-format
    backups (paper decks whose notes all sit under their own heading)."""
    lines = content.split("\n")

    heading_lines = {}
    for i, line in enumerate(lines):
        if line.startswith("## ") or line.startswith("# "):
            heading_lines[line] = i

    insertions = []
    for note in notes:
        heading = note["heading"]
        if heading not in heading_lines:
            print(f"  Warning: heading not found, skipping: {heading[:50]}")
            continue

        h_line = heading_lines[heading]
        end_line = len(lines)
        for j in range(h_line + 1, len(lines)):
            if lines[j].startswith("## ") or lines[j].startswith("# "):
                end_line = j
                break

        notes_block = f"\n::: {{.notes}}\n{note['content']}\n:::\n"
        insertions.append((end_line, notes_block))

    insertions.sort(key=lambda x: x[0], reverse=True)
    for line_num, block in insertions:
        lines.insert(line_num, block)

    qmd_path.write_text("\n".join(lines), encoding="utf-8")
    print(f"Restored {len(insertions)} notes to {qmd_path.name} (v1 backup)")
    return len(insertions) == len(notes)


def restore(name: str, missing_ok: bool = False, force: bool = False,
            exact: bool = False, quiet: bool = False) -> bool:
    """Restore notes from .speaker-notes/ into QMD. False when refused."""
    deck = resolve(name)
    backup_path = deck.notes_json
    if not backup_path.exists():
        if missing_ok:
            return True
        sys.exit(f"Error: No backup found at {backup_path}")

    qmd_path = find_qmd(name)
    content = qmd_path.read_text(encoding="utf-8")
    backup_text = backup_path.read_text(encoding="utf-8")
    mine = _payload(qmd_path, content)
    if mine == backup_text:
        _remember(deck.slug, backup_text)
        _mark_clean(qmd_path)
        if not quiet:
            print(f"{qmd_path.name} already has these notes")
        return True
    if mine is not None:
        # The deck has other notes. Replacing them is safe only when they are
        # the version last backed up from or restored to this checkout.
        seen = _load_seen().get(deck.slug)
        if not force and seen == _sha1(backup_text):
            if not quiet:
                print(f"{qmd_path.name} was edited since the last backup; "
                      f"nothing newer to restore")
            return True
        if not force and seen != _sha1(mine):
            print(f"{qmd_path.name}: notes left alone. They differ from the backup "
                  f"and were never backed up from here.\n"
                  f"  Keep this deck:  backup_notes.py backup {deck.slug} --force\n"
                  f"  Keep the backup: backup_notes.py restore {deck.slug} --force")
            return False
        content = strip_qmd_notes.strip_notes(content)

    if exact:
        wanted = json.loads(backup_text)
        if isinstance(wanted, list) or wanted["stripped_sha1"] != _sha1(content):
            print(f"{qmd_path.name}: the slides differ from the ones the notes were "
                  f"backed up with, so the notes were not touched.\n"
                  f"  Place them by slide: backup_notes.py restore {deck.slug}")
            return False
    # A restore that had to drop a note is not remembered, so the next backup
    # refuses to replace the complete version with the incomplete one.
    complete = _write_restored(qmd_path, content, backup_text)
    if complete:
        _remember(deck.slug, backup_text)
        _mark_clean(qmd_path)
    return complete


def _write_restored(qmd_path: Path, content: str, backup_text: str) -> bool:
    """Put the notes into the stripped deck. False when a note found no place."""
    data = json.loads(backup_text)
    if isinstance(data, list):
        return _restore_v1(qmd_path, content, data)

    if _sha1(content) == data["stripped_sha1"]:
        restored = _reinsert_exact(content, data)
        if data.get("original_sha1") and _sha1(restored) != data["original_sha1"]:
            sys.exit(f"Error: exact restore of {qmd_path.name} did not "
                     f"reproduce the original; nothing written")
        qmd_path.write_text(restored, encoding="utf-8")
        extra = " + title-slide notes" if data.get("title_notes") else ""
        print(f"Restored {len(data['notes'])} notes{extra} to "
              f"{qmd_path.name} (exact)")
        return True

    print(f"  {qmd_path.name} changed since the backup; anchoring notes to "
          f"the lines they followed")
    return _restore_by_anchor(qmd_path, content, data)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("action", choices=["backup", "restore"])
    ap.add_argument("deck", nargs="?", help="default: every deck")
    ap.add_argument("--force", action="store_true")
    ap.add_argument("--exact", action="store_true")
    ap.add_argument("--quiet", action="store_true")
    args = ap.parse_args()

    # Every deck is addressed as genre/name in a sweep, so it stays
    # unambiguous even if two genres ever share a deck name.
    sweep = args.deck is None
    if sweep and args.force:
        ap.error("--force needs a deck name")
    names = [d.slug for d in deckpath.all_decks()] if sweep else [args.deck]

    ok = True
    for name in names:
        if args.action == "backup":
            ok &= backup(name, force=args.force, quiet=args.quiet)
        else:
            # In a sweep, a deck without a backup is simply not restored
            # (the usage says "all backed-up files"); by name it is an error.
            ok &= restore(name, missing_ok=sweep, force=args.force,
                          exact=args.exact, quiet=args.quiet)
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
