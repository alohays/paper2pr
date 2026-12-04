# Visual Design, Motion, and Surgical Higgsfield Upgrade Plan (aSSIST MBA 2026 Fall)

Date: 2026-12-04
Branch: `claude/assist-2026f` (isolated worktree `/Users/iyunseong/maangeek/paper2pr-assist`)
Scope: Visual craft, SVG/chart elevation, automatic CSS/RevealJS motion, and 3 surgical Higgsfield CLI assets across all 7 decks (332 slides). Zero changes to slide meaning, narrative structure, speaker scripts, or remote click counts (`.fragment` counts and `[-> k/n]` cues preserved 100%).

## Locked Design Decisions

1. **Aesthetic Direction**: Editorial minimal extending `clean-academic.scss` (`#FFFFFF`, `#012169`, `#B9975B`, `#F8FAFC`).
2. **Click Fidelity**: 100% click-count preservation across all 7 decks; animations trigger automatically on `.present` slide entry and settle cleanly for `@media print` / Decktape PDF export.
3. **Surgical Higgsfield Scope (Top-Tier Models, 3 Focused Pillars)**:
   - Target 1 (`gpt_image_2_6`, 2K): `assist-2026f-1` S08 (*Moravec's paradox*) editorial split artwork on clean white ground.
   - Target 2 (`seedance_2_5`, 1080p 5s seamless muted loop): `assist-2026f-5` S09 (*02 World Models* divider) dark-navy abstract trajectory backdrop registered in `videos.json` (`local_only: true`).
   - Target 3 (`recraft_v4_1`, `--model_type vector`): unified navy-gold minimal vector icon set for `assist-2026f-1` S38 (4 deployment barriers) and `assist-2026f-lab` S05-S09 (4 lab workflow stages).
4. **Two-Phase Schedule**:
   - **Phase 1 (before 2026-12-04 18:10 KST)**: Shared `assist-motion.css` + `assist-2026f-1` visual overhaul (S03, S04, S05, S08, S10, S17, S21, S24, S38, S43) + zero-risk visual/motion polish on `assist-2026f-2` and `assist-2026f-3` (preserving all `.visual-stack .fragment { transition: none; }` steppers).
   - **Phase 2 (overnight before 2026-12-05 08:30 KST)**: Full visual and motion upgrade of `assist-2026f-4`, `assist-2026f-4b`, `assist-2026f-5`, and `assist-2026f-lab`.

## Verification Gates (Both Phases)

- `quarto render` cleanly with zero errors.
- `python3 scripts/quality_score.py <deck>` maintains `100/100 [EXCELLENCE]` on all 7 decks.
- `python3 scripts/check_advance_cues.py <deck>` reports `OK` with unchanged fragment/click counts.
- Headless Chrome `1280x720` DOM check (`overflow=0`, `brokenImgs=0`, `hangul=0`, `katexErr=0`) plus direct visual inspection of upgraded slide screenshots.
- `python3 scripts/backup_notes.py backup <deck>` refreshed after every deck update.
