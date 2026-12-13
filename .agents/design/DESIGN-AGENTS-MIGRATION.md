# DESIGN-AGENTS-MIGRATION.md

The tracking notes of this project left the nested repository `.claude/` for `.agents/<type>/`, tracked and published by this repository, which is public.
Approved by the user in `/design` on 2026-12-13, eight decisions together, then a redaction list after a confidentiality read of every note.
It applies the project-level layout of `~/dotfiles/.agents/design/DESIGN-AGENT-LAYOUT.md` and follows its two precedents, `site-alisp/.agents/design/DESIGN-AGENTS-MIGRATION.md` (public parent, 2026-12-09) and `eds-prise/.agents/design/DESIGN-AGENTS-MIGRATION.md` (private parent, 2026-12-10).
It lifts, for this project, the refusal of 2026-09-30 to publish the notes (`~/dotfiles/.agents/design/DESIGN-CLAUDE-REPO.md`).

## Decision, eight parts approved together

1. **This repository tracks `.agents/` and `AGENTS.md`, and publishes them.** `AGENTS.md` at the root is the single source of the project instructions, made from `.claude/CLAUDE.md`; the root `CLAUDE.md` holds `@AGENTS.md`.
2. **Every note was read in full for confidentiality before the first commit**, and the user ruled on each finding: the section on the read.
3. **Two paths stay out**, named in the root `.gitignore`: `/.agents/handoff/` and `/.agents/screenshots/`. `/.claude/` stays ignored.
4. **Renames**: `DEFERRED.md` became `plan/PLAN-DEFERRED.md`; `PLAN.md` and `PLAN-FEAT.md` went to `plan/`; the seven `DESIGN-*` to `design/`; `DOCX-GT-WIDTH.md` and `DOCX-TEMPLATE.md` became `design/DESIGN-DOCX-GT-WIDTH.md` and `design/DESIGN-DOCX-TEMPLATE.md`, `DOCX-` being no note type; the RECO went to `reco/`, the empty `HANDOFF.md` to `handoff/`, the ignored `screenshots/` to `.agents/screenshots/`. Links and live citations were rewritten; dated narratives keep the former names.
5. **The nested history is archived as a bundle and not imported**: `~/archive/pro-misc/quarto-hebstr-doc-claude-notes-2026-12-13.bundle`, 169 commits, verified complete and read back (`b28c41a:CLAUDE.md`) on 2026-12-13. The two `git -C .claude show b28c41a:CLAUDE.md` recovery paths now point at the reading procedure of `AGENTS.md`, section « Tracking notes ».
6. **`.claude/` was removed whole**, `settings.local.json` and its seven permission entries included.
7. **The gate**: `prose-lint` keeps running on the notes, and its one hit (an en-dash range in `DESIGN-DOCX-TEMPLATE.md`) was rewritten as words; `.claude/prek.toml` went with `.claude/`. The `end-of-file-fixer` hook scoped to `^\.agents/` is not in the root `prek.toml` yet: « Open ».
8. **The machine-wide records follow**: live references to the former paths in the memories and in `~/dotfiles` are rewritten, dated narratives left as records.

## Why `AGENTS.md` at the root, against keeping `.claude/CLAUDE.md`

The brief that opened the design kept `.claude/CLAUDE.md` in place, the rules file listing `CLAUDE.md` among what Claude Code reads under `.claude/`.
Section 5 of the `commit` skill is skipped only when `<project>/.claude` does not exist and a note folder sits under `.agents/`; a `.claude/` with no repository of its own is the shape that section does not handle (`DESIGN-AGENT-LAYOUT.md`, « Open »).
Keeping `.claude/CLAUDE.md` would therefore have waited on a skill fix owed elsewhere, where the root `AGENTS.md` of both precedents and of premise 5 of `DESIGN-AGENT-LAYOUT.md` costs no tool change.
What it gives up: the brief's line, and the local permission entries.

## The confidentiality read of 2026-12-13

A category scan came first: no e-mail, IP or patient identifier, and every private project name it found already on `origin/main` of the public `hebstr/dotfiles`.
Four parallel agents then read the 14 notes and `CLAUDE.md` in full, each checking its findings against that same `origin/main`, and every high or medium finding was re-checked by hand before it reached the user.
The scan had missed what the read found: content of private consumer projects beyond their names.
Redacted on the user's ruling, before the first commit, so that no published commit ever held them:

- a verbatim figure caption of a private statistical report, in `DESIGN-DOCX-TEMPLATE.md`, « Faits qui contraignent la refonte », replaced by a neutral caption that keeps the defect;
- the place a private report was rendered, in `DESIGN-DOCX-GT-WIDTH.md`, « Le diagnostic du 2026-09-11 est réfuté par une table du même document »;
- a study count in a figure label, in two paragraphs of `DESIGN-DOCX-GT-WIDTH.md`, the truncated label alone kept;
- the name and file names of an unpublished consumer project, in `DESIGN-DOCX-GT-WIDTH.md`, « What stays open », and in `RECO-SHORTCODES-EXTRACTION.md`, « Reopened »;
- a report file name carrying the author's programme, in `DESIGN-GT-FIT.md`.

Kept on the user's ruling: the chunk labels, table and figure numbers and section headings of one consumer report, generic method words once the passages above went.
Kept as low: project names and paths already public in `hebstr/dotfiles`, the machine name `ju-TP2`, comment-store hashes, capture file names, and an open link-spoofing edge case of `filters/collab-comments.lua`, which the published code already carries.
No credential was found.
The originals survive in the bundle only, which stays local.

## The weakest assumption

The section 5 skip of the `commit` skill holds while `.claude/` stays absent. A `settings.local.json` Claude Code writes again on a « don't ask again » brings `.claude/` back, and the project falls into the unhandled shape.
Measured on 2026-12-13: none had reappeared in `~/dotfiles`, `site-alisp` or `eds-prise` since 2026-12-10. The recreation itself is untested.

## Rejected

- **`.claude/CLAUDE.md` kept and tracked through `/.claude/*` plus `!/.claude/CLAUDE.md`**: the section on `AGENTS.md`.
- **A nested repository at `.agents/`**, private: the request named the public parent; it stays the answer for a project whose notes cannot be published.
- **Staying nested**: against the request.
- **Importing the nested history**: 169 commits never read for confidentiality, every past version of the redacted passages among them, against a bundle that keeps them recoverable.
- **Excluding `DESIGN-DOCX-TEMPLATE.md` and `DESIGN-DOCX-GT-WIDTH.md` instead of redacting them**: the two notes of the DOCX subsystem would have been versioned nowhere, for five passages a redaction removes without touching a technical point.
- **Publishing the notes as they stood**: the high finding alone named the subject of a third party's unpublished study.

## Open

- **`end-of-file-fixer` scoped to `^\.agents/` is not in the root `prek.toml`.** The edit was refused on 2026-12-13 by the auto mode classifier, which gave no verdict, and was not retried. It is the line `{ id = "end-of-file-fixer", files = '^\.agents/' },` in the `pre-commit-hooks` block, as in `site-alisp/prek.toml`.
- **No mechanism keeps a private consumer's content out of a new note.** The read covered the notes of 2026-12-13; a note written later is published with whatever a session puts in it, and `gitleaks` matches credentials, not prose. Both precedents wrote a routing rule into their `AGENTS.md` for their own sensitive class; none was approved here.
- **Four citations of CDP drivers do not resolve for a public reader**, the drivers living in the ignored `.agents/screenshots/` (`AGENTS.md`, `DESIGN-GT-FIT.md`, `PLAN.md`).
- **The captures `DESIGN-COLLAB-COMMENTS.md` names under `.claude/screenshots/threads-stair*`** were no longer on disk at the move; the dated measurement keeps the former path as record.
