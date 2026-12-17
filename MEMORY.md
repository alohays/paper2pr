# Project Memory

Corrections and learned facts that persist across sessions.
When a mistake is corrected, append a `[LEARN:category]` entry below.

---

<!-- Append new entries below. Most recent at bottom. -->

## Workflow Patterns

[LEARN:workflow] Requirements specification phase catches ambiguity before planning → reduces rework 30-50%. Use spec-then-plan for complex/ambiguous tasks (>1 hour or >3 files).

[LEARN:workflow] Spec-then-plan protocol: AskUserQuestion (3-5 questions) → write the MUST/SHOULD/MAY requirements at the top of the plan file `quality_reports/plans/YYYY-MM-DD_description.md` → declare clarity status (CLEAR/ASSUMED/BLOCKED) → get approval → then draft the rest of the plan.

[LEARN:workflow] Context survival before compression: (1) Update MEMORY.md with [LEARN] entries, (2) Ensure session log current (last 10 min), (3) Active plan saved to disk, (4) Open questions documented. The pre-compact hook displays checklist.

[LEARN:workflow] Plans, specs, and session logs must live on disk (not just in conversation) to survive compression and session boundaries. Quality reports only at merge time.

## Documentation Standards

[LEARN:documentation] When adding new features, update BOTH README.md and AGENTS.md immediately to prevent documentation drift. Stale docs break user trust. (The upstream `guide/` this entry used to name was removed in 2026-08; AGENTS.md is the single canonical description.)

[LEARN:documentation] Always document new templates in the AGENTS.md folder tree with a purpose description. Template inventory must be complete and accurate.

[LEARN:documentation] (Historical; the upstream `guide/` was removed in 2026-08.) The guide was meant to be generic (framework-oriented) not prescriptive, with templates for multiple workflows. This repo's docs now describe one framework, single Quarto path, and are allowed to be prescriptive.

[LEARN:documentation] Date fields in frontmatter and README must reflect latest significant changes. Users check dates to assess currency.

## Design Philosophy

[LEARN:design] (Historical; the constitutional-governance and requirements-spec templates this entry described were removed in 2026-08.) The upstream template favored framework-oriented rules users customize to their domain. This repo is one framework for one presenter, single Quarto path, and its rules are allowed to be prescriptive; requirements are free-form markdown in the plan file (see `plan-first-workflow.md`).

[LEARN:design] Quality standard for documentation additions (AGENTS.md, README.md): useful + pedagogically strong + drives usage + leaves great impression + improves upon starting fresh + no redundancy + not slow. All 7 criteria must hold.

[LEARN:design] (Historical; the LaTeX/Beamer and R paths were removed in 2026-08.) The upstream template aimed to serve any academic workflow. This repo targets exactly one: Quarto RevealJS decks for paper reviews, invited talks and course lectures. Test recommendations against those three genres, not against other toolchains.

## File Organization

[LEARN:files] Specifications are free-form markdown at the top of the plan file in `quality_reports/plans/`, not a separate specs document.

[LEARN:files] Templates belong in `templates/` directory with descriptive names. Currently have: session-log.md, speaker-notes-report.md (the upstream template set was removed in 2026-08).

## Constitutional Governance

[LEARN:governance] (Historical; the constitutional-governance template this described was removed in 2026-08.) Constitutional articles distinguish immutable principles (non-negotiable for quality/reproducibility) from flexible user preferences. Keep to 3-7 articles max.

[LEARN:governance] (Historical; the constitutional-governance template this described was removed in 2026-08.) Example articles: Primary Artifact (which file is authoritative), Plan-First Threshold (when to plan), Quality Gate (minimum score), Verification Standard (what must pass), File Organization (where files live).

[LEARN:governance] (Historical; the constitutional-governance template this described was removed in 2026-08.) Amendment process: Ask user if deviating from article is "amending Article X (permanent)" or "overriding for this task (one-time exception)". Preserves institutional memory.

## Skill Creation

[LEARN:skills] Effective skill descriptions use trigger phrases users actually say: "check citations", "format results", "validate protocol" → Claude knows when to load skill.

[LEARN:skills] Skills need 3 sections minimum: Instructions (step-by-step), Examples (concrete scenarios), Troubleshooting (common errors) → users can debug independently.

[LEARN:skills] Domain-specific examples beat generic ones: citation checker (psychology), protocol validator (biology), regression formatter (economics) → shows adaptability.

## Memory System

[LEARN:memory] (Historical; personal-memory.md was never carried into v2.) MEMORY.md commits generic patterns; machine-local state lives in `CLAUDE.local.md` and `.claude/settings.local.json`, both gitignored → cross-machine sync + local privacy.

[LEARN:memory] (Historical; upstream-template behaviour, removed in 2026-08 - no merge-related hook exists; the only .git hook installed is the pre-commit Korean gate.) Post-merge hooks prompt reflection, don't auto-append → user maintains control while building habit.

## Meta-Governance

[LEARN:meta] (Historical; the repo stopped being a fork-me template in 2026-08.) Repository dual nature requires explicit governance: what's generic (commit) vs specific (gitignore) → prevents template pollution.

[LEARN:meta] (Historical; the guide/ this pointed at was removed in 2026-08 - the kernel stands: we follow our own rules.) Dogfooding principles must be enforced: plan-first, spec-then-plan, quality gates, session logs.

[LEARN:meta] (Historical framing; the fork-me rationale went with the template in 2026-08, but the rule itself stands.) Infrastructure and docs work doesn't create session logs in quality_reports/ → those are for deck work (slides, analysis), not meta-work.

## Course Architecture

[LEARN:course-continuity] W13 introduced policy, feedback and inference delay again after students had worked examples in W02, W06 and W09 → check the delivered slides and recordings before adding a recap. Name the familiar example in one sentence and give the student a new physical quantity to measure.

[LEARN:w13-breadth] Promoting the presenter's choice of a recurring grasp example into the W13 structure displaced history, actuation, sensing and whole-body control → the November 18 ten-chapter hardware survey governs the lecture. Adjust the depth of each explanation for freshmen. Rotate examples across arms, mobile manipulators, quadrupeds and humanoids, and use a grasp only where it teaches contact.

[LEARN:w13-audience] A mixed first- and second-year audience and a joint-design syllabus were assumed for W13 → teach first-years in their second semester. Draw on the presenter's computer-vision and robot-learning expertise to explain what a policy can observe and command, how the body responds and which evidence would explain an outcome.

[LEARN:course-architecture] Put hardware foundations early as the bridge into robot learning → teach the robot-learning sequence first, then use hardware, control, and mechanical engineering as a late special module that synthesizes the physical stack.

[LEARN:authoring] Shortened personal-site labels can silently change an explicitly supplied public identity reference → when the presenter supplies exact author URLs, preserve the scheme and trailing slash in visible copy unless they ask for display aliases.

[LEARN:qa] `scripts/shoot_slides.py` stops when `Reveal.isLastSlide()` becomes true, before revealing fragments on the last physical slide → an all-state audit must continue until the last slide has no `.fragment:not(.visible)` elements.

[LEARN:authoring] Preserving source slide markup after cuts can leave stale audience-facing section numbers → keep original section numbers only in provenance attributes, and renumber every visible section-local label from 01 in the delivered sequence.

[LEARN:publishing] Moving only a deck's public endpoint does not move source ownership → when the project repository must own the presentation completely, transfer the editable source, assets, validation history, and note-free bundle together, then remove the deck-specific tree from Paper2PR; `publish: false` alone only excludes a deck from Paper2PR Pages.

[LEARN:design] A faithful 1920 x 1080 port can still look undersized after fitting inside Reveal's 1280 x 720 canvas → measure each fully revealed content bound and scale the centered inner block per slide; never apply one global zoom when dense result slides have less safety margin than sparse title or closing slides.

[LEARN:script-tone] Repeating autonomy and provenance caveats for every robot demo → teach source literacy once, let manifest captions carry later labels, and use each subsequent demo for a distinct capability-first insight; add only a few rounded local-currency anchors when dollar figures need intuition.

[LEARN:naming] Calling the DGIST HSS118 course "Future Literacy" (a gloss of the Korean course name) → its official English name is "Seminar for Comprehensive Competency Cultivation" (SCCC; DGIST portal, confirmed 2026-09-13): write it in full on first use and SCCC after, let the series `course:` field be the single source for slide subtitles and the landing page, and keep "Physical AI for Everyone" as the term's theme title only, never as the course name.

[LEARN:publishing] Checking only the visible page after a course rename → also check document titles, descriptions, Open Graph and Twitter metadata, preview images, generated search indexes, series locks, roadmap slides, and linked external decks; a current page does not prove that a third-party preview cache has refreshed.
[LEARN:pedagogy] Opening a first-year class with several scenes from earlier weeks made students depend on memory → establish a new scene and define the idea in everyday words first. Mention one earlier example in a complete sentence, and keep the rest of the prior-course evidence in instructor references.

[LEARN:terminology] Translating industry terms differently across the W13 plan, diagrams and speaker notes obscured the words students will find on real spec sheets → use the original English term, give a plain Korean explanation at first teaching use, and retain Korean names for glossary searches.

[LEARN:lecture-opening] Reintroducing the lecturer and recapping unrelated guest talks interrupted a returning class → open from the AI and data topics the students have studied, state today's hardware question directly, and give the answer to the first film during its own screen.

[LEARN:lecture-navigation] Unconnected component lessons and repeated rhetorical questions obscured the course structure → show the complete agenda with the current chapter highlighted, explain the practical reason to study each part, and reserve prediction time for questions the students can actually resolve.

[LEARN:hardware-examples] A single manufacturer's films dominated a cross-platform survey → choose Chinese, Korean and research platforms for their specific physical jobs, data collection methods and measured results, with a source beside each visual.

[LEARN:hardware-motion] A product still made it hard to see how a person controls a robot → show the input and response in the same short film, and let students watch the different interfaces together. Use actual task footage for comparisons whose meaning depends on motion.

[LEARN:publishing] Checking only the visible page after a course rename → also check document titles, descriptions, Open Graph and Twitter metadata, preview images, generated search indexes, series locks, roadmap slides, and linked external decks; a current page does not prove that a third-party preview cache has refreshed.

[LEARN:audience] Assuming DGIST W06 students retain language-model training and data-scaling foundations from W02 → plan the October 2 lecture for first-year students with almost no background; rebuild those intuitions before action data, and use The Paradigm Shift Toward Embodied AI as a brief callback rather than a prerequisite.

[LEARN:lecture-scope] Centering the DGIST W06 human-data chapter on EgoSuite → use it as one public-data scale example alongside Generalist and Dyna-2; the closing chapter gives equal attention to purpose-collected demonstrations and first-person viewpoint restrictions, then introduces LAPA and video JEPA through intuition and potential, with no equations.

[LEARN:source-visuals] Replacing the Stanford CS25 source visuals with newly invented examples and analogies for DGIST W06 → preserve Wei and Chung's original visual argument, including live drawing states, as much as possible; achieve novice readability and the nine-minute budget through selection, sequencing, focused framing, and concise Korean explanation.

[LEARN:visual-reconstruction] Interpreting "use the original lecture visuals" as pasting source screenshots or replaying source clips → inspect those screens privately, then reconstruct their key concepts, diagram relationships, and drawing progression as our own large-type teaching graphics with the presenter's Korean explanation. For DGIST W06 the user explicitly rejects showing the source lecture itself; retain the nine-minute limit and first-year accessibility.

[LEARN:source-selection] Treating the earlier DGIST W06 reconstruction preference as a permanent ban on source-slide imagery → the user revised this on 2026-09-28: prefer original research demos, figures, or source-slide captures when their quality is better, preserve originals and cite them, and use authored visuals where they teach better or sources are unavailable after a documented review-and-improvement cycle. Select per page; retain the novice audience and timing constraints.

[LEARN:references] Updating chapter-specific research records while leaving the canonical outline's source list at its initial collection state → synchronize the main source index with the selected lectures, papers, datasets, and demos, including dates, teaching roles, original links, and local archives; distinguish inspected-only alternatives from material actually used.

[LEARN:render-audit] Rapid raw browser screenshots can lag one transition behind an accurate DOM state → capture after a stabilized accessibility observation and verify question/answer frames visually before trusting a full-deck screenshot audit.

[LEARN:fragment-layout] A hidden list in a later fragment can trigger the theme’s slide-wide video height cap → inspect each visible state and explicitly reserve the intended height for video-only states, including max-height as well as height.

[LEARN:delivery] An in-app preview cannot establish that a separate speaker window works in the classroom browser → validate the presenter’s chosen browser, Korean notes, current/upcoming synchronization, and timer. DGIST W06 is intended for Chrome.

[LEARN:motion-evidence] A still from a robot demonstration can hide the very motion a lecture needs to teach → use authentic short source clips for recovery, leader/follower control, learned execution, distributed collection and synchronized viewpoints, while retaining static diagrams for careful explanation. Preserve source playback speed and distinguish observed execution from decoded model predictions.

[LEARN:teaching-clarity] A faithful research montage with only condition labels can leave first-year students unsure what to compare → establish the starting scene, name the alternative actions, enlarge the result frames and mark the object that changes. Repeat a consistent lecture route at chapter transitions, pairing the previous takeaway with the next question.

[LEARN:verbatim-script] Mixing operational instructions into spoken sentences interrupts verbatim reading → keep spoken prose complete and separate from non-spoken controls, and make question follow-ups work without an audience response. For DGIST W06, use a warm, moderately formal Korean register and concrete examples. The presenter's September 29 request explicitly supersedes the earlier no-stage-direction preference: add minimal, bold right-arrow cues at every reveal and page boundary, with separate video and already-budgeted reflection waits.

[LEARN:script-navigation] Treating every paragraph or every fragment element as a click boundary → match the actual visible-state sequence and count unique fragment indices, because fade-out and incoming elements often share one press. Cue new content before describing it, start in-page videos after their introduction, and wait for entry videos without inventing another start click.

[LEARN:lecture-outcome] Prioritizing explanatory mastery by default for DGIST W06 → the presenter selected interest in the scale and potential of current robot research as the primary outcome. Basic understanding supports credible excitement; preserve strong demonstrations and personal relevance, and prefer a brief prediction and the existing closing reflection over frequent assessment or architecture memorization.

[LEARN:svg-viewports] Relying on nested SVG width/height attributes and a letterboxed viewBox for source crops → deck-wide SVG sizing rules can override the geometry, and the viewport can expose neighboring source content inside letterbox gaps. Give each nested viewport matching explicit CSS dimensions, fit its aspect ratio exactly to the crop, and verify it inside the actual rendered deck.

[LEARN:presenter-events] Assuming a popup capture-phase message listener always classifies a slide before the notes DOM changes → actual Chrome delivered the mutation observer first, leaving the reset one event late. Track physical changes from the parent Reveal events, consult its public state in the observer, and verify physical and fragment navigation in the real speaker window as well as a protocol mock.

[LEARN:script-terminology] Phonetically respelling English names and acronyms in Hangul, or replacing established technical terms with forced Korean translations → retain the original English spelling in speaker scripts (for example LLM, gripper, token, pre-training, world model, LAPA, and V-JEPA 2-AC). The presenter reads English fluently and DGIST students can follow Korean-English mixed speech. Explain unfamiliar concepts plainly on first use, keep ordinary narration natural in Korean, and do not equate a smaller Hangul-character count after this edit with a shorter delivery time.

[LEARN:prediction-animation] Accumulating input/target/task rows hides the moving prediction boundary → keep the source passage fixed, move an underline to the active next token, and show one changing input-prefix/target pair. Explain that training gets its target from the original text, while autoregressive generation appends the model's chosen output. Sequential teaching reveals do not imply that training positions must be computed sequentially.

[LEARN:source-speakers] Introducing a reference lecturer as someone who "lectured together" can imply a connection to the presenter's own event → omit unnecessary source-speaker names from narration and credit them accurately in footnotes. Use direct concept explanations; retain names in spoken text only when the identity matters, such as reconnecting to an earlier lecture in this course.

[LEARN:novice-design-comparisons] Showing abstract more-structure/less-structure curves before students know what a design choice is → introduce a concrete split-versus-shared reading/writing example, clarify that both models learn from data, then guide attention through low- and high-compute regions of the conceptual graph. Do not present illustrative architecture choices as measured evidence for the curves.

[LEARN:modality-bridge] Introducing modality only after action appears, while the perception example already includes a gripper → first show a text-only LLM, add a cup-and-drawer image without a gripper, define modality and multimodal visibly, and name the LLM-based vision-language example as MLLM/VLM. Then extend the output to action on the next slide. Text is already a modality; audio is an example, not an implied capability of every displayed model.

[LEARN:experience-records] Asking what else to save without showing how an agent acts → first establish the observation–action–environment loop, then align camera frames, human commands, and measured robot state at one moment to build a training pair. Distinguish current state from commanded action and later outcome; frame reward as an RL evaluation signal without making it mandatory for every demonstration.

[LEARN:capture-costs] Explaining only the inconvenience of demonstrations before UMI → foreground the collection-time robot, teleoperation equipment, setup and resets, then show how a handheld camera-and-gripper interface removes the need for a robot during capture. Keep later robot deployment explicit.

[LEARN:source-video-transfer] Treating adjacent publisher media as interchangeable evidence of transfer → inspect the actual footage and source labels; distinguish human capture, retargeting visualization, and real robot execution. Label separately edited capture/execution excerpts and preserve original speed markers. Use a dedicated review tab while the presenter is actively rehearsing.

[LEARN:world-model-story] Leading novice world-model explanations with method taxonomies and missing robot labels → start from an embodied view, a short proprioception exercise, and watching someone else's action and outcome. Then introduce prediction, reuse the cup/drawer task, and compare visible-frame versus learned-feature targets. For DGIST W06, football is the main observational example, golf is spoken only, and DreamDojo/Genie 3 plus V-JEPA/LeWorldModel replace the earlier LAPA-centered chapter. Ego RGB is not proprioception itself; real-world ego collections exist; broader-video learning remains a research opportunity. Generative models can compute in latent space internally.

[LEARN:entry-video-briefing] Reading a multi-sentence introduction after entering a five-second autoplay clip → give the viewing instruction before the preceding page advance and begin the video page with its wait cue. For unfamiliar simulations, identify the controlled object, target, and panel roles before the reveal.

[LEARN:review-evidence] Treating missing content in a bulk image preview as a confirmed rendering defect → reopen the exact individual PNG and compare its hash with the initial artifact. Retract a finding when unchanged pixels show complete content; distinguish a preview observation limitation from a slide defect before modifying source.

[LEARN:quarto-publication] Trusting a render exit code in a hidden managed-worktree path → verify project discovery and the presence of actual SVG/video elements. For DGIST W06, Quarto ignored the project in the hidden path; exporting the clean staged Git tree to a non-hidden temporary directory reproduced CI correctly without changing the framework. Inspect the effective shared Git hook separately when a test assumes .git is a directory.

[LEARN:script-publication] Checking only the deployed slide appearance → audit the staged Git blob before the first push, scan the actual public source/HTML, and open the public speaker view. Verify the local scripts and backup remain unchanged, and exclude preparation records that may quote them. DGIST W06 published with zero note blocks while all58local scripts remain available.

[LEARN:aligned-record-order] Placing demonstrated action between camera and measured state can look like the state is an unchanged action outcome → group camera and current measured robot state first as the observation, then place the aligned human action underneath. Explain each column as one timestamp and later state as the next record.

[LEARN:first-use-terms] Defining important abbreviations only in narration or several pages after first use → pair a visible full form with a brief spoken meaning at the first teaching use. Audit original figure/video labels as well as QMD/SVG text; GPU appeared inside a source raster. UMI, IMU and V-JEPA need deliberate first-use treatment. Define egocentric/exocentric visibly in existing scenes without adding slides.

[LEARN:research-autonomy] Asking the presenter to supply examples for an explicitly delegated literature search → for DGIST W09, discover primary sources independently; use the RoboDojo lead and ask about classification or emphasis rather than routine source-finding.

[LEARN:learning-signal-comparisons] Calling the shared comparison column "target" can make an RL reward sound like a correct action label → use "learning signal" or "What tells it how to improve?" when comparing self-supervised learning, imitation and reinforcement learning.

[LEARN:media-provenance] Treating no re-encoding as proof of identical downloaded bytes → yt-dlp may automatically normalize M4A containers. Use --fixup never for wire originals, label normalized containers separately, and compare encoded packet hashes when verifying losslessness.

[LEARN:lecture-anchor] Carrying the earlier drawer-and-cup example into DGIST W09 by default → use making coffee as the common scenario, explicitly selected by the presenter on 2026-10-11; preserve each research demo's actual task and do not imply that unrelated clips form one coffee-making rollout.

[LEARN:visual-source-parity] Defaulting to academic or implementation-backed sources ahead of official company demos for DGIST W09 → the presenter explicitly chose equal consideration on 2026-10-11; select by visual clarity, teaching-role fit, provenance and timing, while accurately labeling the scope of each public claim.

[LEARN:archive-provenance] Treating a matching file hash as proof of a faithful Git checkout or publisher response → audit Git tree paths and case collisions, preserve every colliding native blob separately, and label downloader metadata and normalized containers by their actual origin.

[LEARN:local-media-html] Using embed-resources on a reference page with full research videos → mark video elements data-external="1" and verify rendered resource sizes; preserve original media separately without hiding a complete large video inside the HTML.

[LEARN:audit-coverage] Reusing a previous PASS status as current proof → bind section receipts to source, included QMD and rendered hashes, independently recompute clocks and media totals, and retain earlier reviews as dated evidence after changes.

[LEARN:local-browser-preview] Treating a rejected file URL as proof that every local browser preview is unavailable → for an explicitly authorized local web-development preview, use a bounded loopback HTTP server and the documented in-app browser API. Distinguish protocol support from an origin/access denial; never reroute a blocked remote resource or weaken browser policies.

[LEARN:figure-label-spacing] Accepting a source figure after checking only loading and outer bounds → inspect internal label spacing and box padding at presentation size. For W09, use a credited vector teaching adaptation for the cramped Agent/Sensors/Environment diagram and keep the archived original unchanged.

[LEARN:lecture-orientation] Relying on chapter titles alone in a long introductory lecture → show the same complete roadmap at the start and at each major transition, visibly highlighting the current topic; explain why the lecture narrows to manipulation after introducing the broader task families.

[LEARN:dual-system-origin] Introducing robot System 1/2 labels before their human-cognition meaning → first contrast automatic and deliberate thinking with an everyday example, credit the psychology sources, and distinguish this conceptual analogy from literal brain modules or biological equivalence.

[LEARN:manipulation-motivation] Framing DGIST W09's manipulation focus mainly as a convenient teaching example or the presenter's research interest → center the longstanding difficulty of precise manipulation across many linked steps with adaptation and recovery, and the recent progress enabled by robot foundation models. Acknowledge earlier task-specific successes and continuing generalization/reliability limits; coffee illustrates the research motivation.

[LEARN:benchmark-demo-selection] Excluding faded or unranked Agent rows from DGIST W09's demo search → include every RoboDojo-Sim entry with Average Score at least25, including Agent and Agent+VLA. Preserve separate score/success-rate columns, checked date, architecture roles and exact episode provenance; a selected success is not representative performance. The presenter chose PhysicalRSI, GPT-6 Astra and VPP2 for the main comparison.

[LEARN:browser-viewport-verification] Assuming a successful viewport setting persists identically across all in-app tabs → read actual innerWidth/innerHeight on every captured slide and confirm saved image dimensions. Keep earlier narrow-pane captures separate from the verified1280×720 set.

[LEARN:benchmark-paper-version] Treating a paper/leaderboard score mismatch as current without checking the latest paper version → verify version-specific tables. VPP2v2 matches39.26/32.26%; its earlier v1 values are historical. Keep the benchmark WAM distinct from the separately evaluated VLM-planner variant.

[LEARN:semantic-pictograms] Treating empty space inside a teaching diagram as merely a padding problem → use one restrained, reusable task scene to show what abstract entities mean. For W09, a coffee-machine/cup environment links feedback, RL and planning; distinguish observed from predicted scenes, include action-conditioned outcomes, and preserve the actual observation paths of each architecture. Retain quiet text slides where illustration adds no explanatory value.

- [LEARN:recording-grounded-scripts] Generic formal prose and default syllable rates -> use the presenter's recorded questions, mixed polite endings, and measured pacing; clean fillers, keep nonspoken cues separate, and budget full videos explicitly.

- [LEARN:video-script-alignment] Full-clip wait cues and end-result narration at entry -> narrate observed events during playback, anchor outcome statements to their actual frames, continue long explanations on the held final frame, and count overlapping speech/video once.

[LEARN:source-validation] Treating the ACT paper's 100-target setting as evidence against a 90-target public demo → Check the explicitly named official demo source; the ACT project page documents 90 targets at 50 Hz, while the paper reports 100.

- [LEARN:step-script-alignment] Whole-slide note checks can miss statements read after the relevant state disappears -> compare each cue-delimited spoken segment to its actual build state; distinguish target-time overlap from concurrent execution, and capture cursor positions after settling.

[LEARN:lecture-delivery] Prescribing extra classroom thinking time and converting the latest examples into an exercise -> W09 is a 55-minute information-led lecture; use brief orientation and recovery cues, retain questions before/after or through Wooclap, and frame contemporary examples as an update primarily in the narration.

[LEARN:recording-presenter-size] The W09 upper-left 256 x 144 presenter inset was too small in the delivered recording -> the presenter requested 30 percent more width and height; use approximately 333 x 187 on the 1920 x 1080 canvas, retaining the upper-left origin and checking content clearance.
