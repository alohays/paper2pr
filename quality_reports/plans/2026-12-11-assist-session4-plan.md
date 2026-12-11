# Plan: aSSIST Session 4 Integrated Deck (`assist-2026f-6`) & Deck 1 Schedule Fix

**Date:** 2026-12-11
**Target Repo:** `/Users/iyunseong/maangeek/paper2pr-assist` (`claude/assist-2026f`)
**Session:** aSSIST AI & Strategic Management MBA, Session 4 (Fri Dec 11, 2026, 18:30-22:15 KST)

## 1. Confirmed Decisions

- **Architecture:** Single integrated RevealJS deck `Quarto/lectures/assist-2026f-6.qmd` covering Opening, Ethics/Safety/Philosophy lecture, Break & Build Sprint static idle slides, 5 Team Showcase & Q&A slides, and Wrap-up & Closing.
- **Publishing:** `publish: true` on Paper2PR Pages (`landing_group: assist-2026f`, `landing_slot: "P6"`, `landing_date: "2026-12-11"`, `landing_order: 9`). Class-private Google Drive submission URL is NOT exposed on public slides (written as "Course Google Drive folder" alongside Zoom Chat). Local commit first; push to `origin/main` only after presenter review.
- **Language:** English visible slides (`language.slides: en`) with minimal `language.korean_allowance: 40` strictly to preserve original student team names with English glosses: `Keep Going`, Team 2 (`Mo-mentum`, original name + gloss), `Team 3`, Team 4 (`HanolBot`, original name + gloss), `CleanWorld`. Full Korean speaker notes (local-only, stripped by git clean filter).
- **Ethics Lecture Base (`dgist-2026f-w14` -> `assist-2026f-6`):**
  - Preserve W14 body slides, bespoke styling (`dgist-2026f-w14.css`, `dgist-2026f-w14-fonts.css`), 6 videos (reusing GitHub Release `media-dgist-2026f-w14`), and Korean speaker notes faithfully, shifting wall-clock timestamps from `[13:00]` to `[18:35]`.
  - Remove DGIST-only `Ask anytime` (Wooclap QR) and `_series/dgist-2026f/qa.qmd`.
  - Update `Where we left off` to bridge from aSSIST Dec 4-5 sessions to Ethics & Safety before tonight's Hackathon.
  - Refresh all 4 `As of 27 Nov 2026` slides to **`As of 11 Dec 2026`** with verified developments:
    1. **Tax exam (Slide `two-people`):** National Tax Service officially revoked the pass and imposed a 5-year exam ban on Dec 8, 2026; police investigation continues.
    2. **Riemann Hypothesis proof (Slides `two-people`, `riemann`):** Still machine-certified and not yet peer-reviewed or fully human-understood; Luke Sernau compressed the codebase from 17M to ~300k lines (Nov 25) and early human study guides / arXiv structural analyses have begun appearing. Custom SVG `Figures/lectures/assist-2026f-6/riemann-check.svg`.
    3. **FLI AI Safety Index (Slide `report-card`):** Updated to **Winter 2026** (published Dec 2026, 11 labs): best overall grade dropped from `C+` to **`C`** (Anthropic #1; OpenAI & Google DeepMind `D+`); existential safety at best dropped from `D+` to **`D-`** (7 of 11 labs received `F`). Custom SVG `Figures/lectures/assist-2026f-6/report-card.svg`.
    4. **Anthropic RSP v3.0 & METR / Risk Report (Slide `promises-speed`):** Keep RSP v3.0 discretion & METR ~2x (~1.9x) pace; add Anthropic's Dec 2026 Risk Report raising automated AI R&D catastrophic risk from `low` to `uncertain` (and delaying next frontier pretraining to Jan 2027).
  - Replace `For your essay` with a Hackathon Bridge slide ("3 questions to carry into tonight's build & pitch"), followed by a Room 201 & Zoom Chat Q&A slide.
- **Idle & Showcase Slides:**
  - Opening (18:30-18:35): 3 slides (Title, Tonight's Schedule, Hackathon Final Reminder). Feedback email assumed sent/delivered, so concise 3-5 min reminder.
  - Break 1 (19:25-19:35), Team Build Sprint (19:35-20:45, 70 min), Break 2 & Team 1 Setup (20:45-20:50): 3 clean **static** idle slides (no JS timers; external timer used for build sprint). Build Sprint slide displays 4 milestones (`19:35`, `20:05`, `20:30`, `20:40`), minimum viable demo rule, 50/30/20 rubric, dual submission (`Zoom Chat + Course Google Drive folder`), and 5-team order.
  - Team Showcase & Q&A (20:50-22:05): 5 slides (1 per team) showing Team #, Original + English team name, one-line topic, time slot, and Up Next. Interactive **10:00 Pitch Timer** (`Start/Pause [T]`, `Reset [R]`, amber at 2:00, red at 1:00/0:00, silent by default) + **`Switch to Q&A [Q]`** toggle that hides the timer and switches cleanly to a timer-free `Open Q&A · Room 201 & Zoom Chat` view.
  - Wrap-up & Closing (22:05-22:15): 2 slides (3-Day Physical AI Full Arc summary + Thank You & Contact slide with Yunsung Lee · WoRV / Maum.AI, `sung@maum.ai`, GitHub, LinkedIn, Blog, and Paper2PR Slides URL + QR code).
- **Deck 1 Schedule Fix (`assist-2026f-1.qmd`):** Update Slide 4 (`Deliverables, rubric, and Dec 11 format`) and Slide 40 (`Next week (Dec 11): Physical AI Hackathon`) plus matching Korean notes from the superseded `20 min pitch + 10 min Q&A` to the finalized Dec 11 schedule (`50 min ethics + 70 min build + 5 teams x (10 min pitch + 5 min Q&A)`).

## 2. Files to Create / Update

- `Figures/lectures/assist-2026f-6/videos.json` (copied from `dgist-2026f-w14` pointing to `media-dgist-2026f-w14` Release)
- `Figures/lectures/assist-2026f-6/figures.yml`
- `Figures/lectures/assist-2026f-6/report-card.svg` (FLI Winter 2026: `C` / `D-`)
- `Figures/lectures/assist-2026f-6/riemann-check.svg` (17M -> ~300k lines, early guides)
- `Figures/lectures/assist-2026f-6/qr-paper2pr.svg` (QR for `https://alohays.github.io/paper2pr/`)
- `Quarto/lectures/assist-2026f-6.deck.yml`
- `Quarto/lectures/assist-2026f-6.css`
- `Quarto/lectures/assist-2026f-6-timer.js`
- `Quarto/lectures/assist-2026f-6.qmd`
- `Quarto/lectures/assist-2026f-1.qmd` (schedule correction on Slides 4 & 40)

## 3. Verification Gates

1. `quarto render` succeeds with 0 errors on `assist-2026f-6.qmd` and `assist-2026f-1.qmd`.
2. `python3 scripts/quality_score.py` scores >= 95/100 (0 blockers) on both decks.
3. `python3 scripts/check_advance_cues.py` passes on both rendered HTML files.
4. `bash scripts/assemble_site.sh`, `python3 scripts/check_site_assets.py`, and `python3 scripts/check_release_media.py` pass with 0 errors.
5. Headless Chrome `1280x720` audit verifies zero overflow across all slides, tests the 10:00 Pitch Timer (`Start`, `Pause`, `Reset`) and `Switch to Q&A` toggle on team slides, and visual inspection of screenshots of all new/modified slides passes cleanly.
6. `python3 scripts/backup_notes.py backup` saves local Korean notes; git pre-commit checks (`check-notes-pre-commit.sh`, `check-korean-pre-commit.sh`) pass on local commit (no push until presenter approval).
