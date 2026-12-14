# The collab-comments docx filter is forked into this repository as hebstr code

Decision of 2026-10-24, designed and implemented the same day. The docx branch of `MikeLydeamore/collab-comments` at tag `v1.1.0` is forked, patched and maintained here, so that a reviewer's Word comments return into the docx render of a consuming document and survive every later render.

The route itself was decided elsewhere and is not reopened here: evaluation and gate in `~/dotfiles/_meta/notes/docs/collab-comments-reco.md`, memory `project_collab_comments_evaluation`. This note holds only what belongs to this repository.

## The fork lives in the docx filter family, because the nesting is outside the Lua gate

`_extensions/hebstr-doc/filters/collab-comments.lua`, declared under `docx:` in `_extension.yml`, alongside `docx-cell-paragraph.lua`, `docx-caption.lua` and `docx-toc-break.lua`.

The alternative shape was the `mcanouil/code-window` nesting, `_extensions/hebstr-doc/_extensions/MikeLydeamore/collab-comments/`, which is the right shape for an unmodified third-party extension. It is disqualified mechanically rather than by label: that path is listed in `.styluaignore` and in `Lua.workspace.ignoreDir` of `.luarc.json`, so a filter placed there is formatted by nothing and type-checked by nothing. Adversarial review under the gate of `rules/lua.md` is the stated reason for choosing this repository, and the nesting is the one location here where that gate does not reach.

The upstream filename is kept rather than renamed `docx-comments.lua` on the prefix convention of the other three docx filters. Diffability against `v1.1.0` is the point of tracking the tag, and `collab-comments` is a proper noun shared with the store directory, the editor extension and the metadata key, not a description of behaviour. The tension with the prefix convention is recorded so it is not re-raised as a defect.

That diffability is semantic rather than byte-level, and deliberately so: StyLua rewrites the file's quoting and its one-line `if ... end` forms the moment it enters the gate the placement was chosen for. The vendored copy the fork was taken from is byte-identical to the tag, verified by git blob sha `827871b64e75f61d959d67c146032f5fdeb4fc54` against `_extensions/MikeLydeamore/collab-comments/collab-comments.lua` in `eds-prise` on 2026-10-24.

## Only the docx branch crosses over

What was dropped is listed in the filter's header block and in the modification notice of `collab-comments.LICENSE`. Upstream stays installable per project if the preview bridge is ever wanted.

The editor half is the subject of the section « The editor half is to be forked too, as a VSIX that no gallery carries ».

## The metadata key and the opt-in are unchanged

The key and the `docx-comments` default are stated in the filter's header block. `filetree.lua` reading `doc.meta[profile]` is this repo's precedent for a filter configured from document metadata rather than from format options.

**Dropping the `filters:` line shifts every body line up by two, and a stored range is an absolute line number**: measured on `eds-prise` on 2026-10-24, all thirteen entries resolve at the current offset and none at minus two. The editor half re-anchored them when the edit was made in Positron (`onDidChangeTextDocument`, thirteen `w:comment` and no skip after the shift); a hand shift was the fallback for an edit made outside it until the section on the unique literal below replaced it. The measurements below were taken with the two lines neutralised as YAML comments, which costs zero lines and leaves the body byte-identical, so the comparison measures the stage and not the shift.

## The stage is post-quarto, measured against the fixture

`at: post-quarto` reproduces the fixture exactly, measured on 2026-10-24 on `docs/csi/csi.qmd` of `eds-prise` with the forked filter and upstream removed: 7 skips on register ranks 3, 6, 7, 8, 9, 11 and 12 (`ff5b7303`, `92c720d6`, `e2cb8393`, `4e385c3f`, `b23f3d50`, `cdc19946`, `3799fd76`), all on `selection occurs only in unsupported rendered structure`, 6 `w:comment` in the delivered docx with the three marker id sets equal to each other and to those six, exit 0 on both formats, no `[WARNING]` and no `[ERROR]`, zero cells failing to end on `w:p`, 21 `w:tbl`. `pre-quarto` was the fallback and was not needed. Why a later stage is worse for a caption is in the filter's header block.

## Three stairs ship, and the two text views became one first

Upstream refuses a comment for two self-imposed reasons, which `rendered_block_texts()` names itself: `add_docx_comments()` walks `doc.blocks` with `ipairs` and never recurses, and `inline_text()` returns `nil` on the first inline that is not `Str`, `Space`, `SoftBreak` or `LineBreak`.

Each stair was rendered on its own, same document and same store:

```
| Stair    | What it lifts                                                    | Skips | w:comment |
| -------- | ---------------------------------------------------------------- | ----- | --------- |
| upstream | nothing                                                          | 7     | 6         |
| 0        | the two text views become one; the claim moves after the rewrite | 7     | 6         |
| 1        | `Blocks:walk` over Para/Plain/Header instead of `ipairs`         | 4     | 9         |
| 2a       | recursion into formatting containers                             | 2     | 11        |
| 2b       | atomic inlines as opaque runs, never split                       | 0     | 13        |
```

Stair 0 is behaviour-neutral by measurement, which is what makes it a safe prerequisite rather than a change of its own. Stair 1 recovers two bullet items and an ordered-list continuation, 2a the two wholly bold paragraphs, 2b the two paragraphs carrying a citation.

The stairs uncovered two defects, whose reasons the filter's comments carry (above `CONTAINER_INLINES` and above the claim in `rewrite_block`):

- **Two text views disagreed on a byte**, `pandoc.utils.stringify` reading a `SoftBreak` as a space where the offset map needs a newline, reachable once the rewrite view widened. `test_the_counting_view_reads_a_soft_break_as_the_rewrite_does` pins the single view and was checked red against a reinstated `stringify`.
- **A claim recorded before the rewrite could refuse the block** lost the comment with an empty stderr, reachable from stair 2b. `test_a_selection_cutting_an_atomic_inline_is_refused_and_named` pins it and was checked red against the upstream ordering.

**Three divergences of the one view from `stringify` are accepted**: a `SoftBreak` and a `LineBreak` are a newline rather than a space, a `Quoted` contributes its content without the quote characters the writer adds, and a `Note` is empty where `stringify` also drops it. None is reachable from a stored selection, which is literal source text on one line: the source holds `"` where the AST holds `“`, and a footnote's syntax where the AST holds its body.

`doc:walk` visits metadata (measured 2026-10-24); why the count walks the document and the rewrite `doc.blocks` is in the comment above the rewrite walk, and `test_a_selection_landing_only_in_metadata_is_named` holds the pair. `clone()` carries the type-specific fields a reconstruction by constructor would have to repeat, `Link`'s target and title and `Quoted`'s quote type among them (measured 2026-10-24).

## A stale stored range costs the comment no longer, the unique literal carrying it instead

Decision of 2026-10-26, implemented the same day and cut into 1.7.2.

`selected_source_text()` keeps the stored range as its fast path and falls back to the source when that range no longer validates: `comment.selectedText` is accepted when it occurs exactly once in the whole source text, and the drift is named on stderr instead of being reported as a skip. The stored range becomes a diagnostic rather than a gate.

**What decides it is that the range resolves nothing.** `selected_source_text()` returns `literal`, which equals `comment.selectedText` on every success, and its one consumer is `candidate.selection`, matched afterwards against the rendered document. What places a balloon is `occurrences == 1` over the rendered blocks, which the fallback leaves untouched, so the source-side check validates an anchor rather than producing one. It is the third self-imposed refusal of the family the three stairs lifted, and the first two were lifted on exactly this reading.

**The incident, measured on `eds-prise` on 2026-10-26.** The recabling of the root scripts moved the `setup` chunk of `docs/csi/csi.qmd` under every anchor of the store: `b2eaa4d` added `source("_common.R")` there, taking the body from 690 lines to 691, and `7d97a4d` then removed both that line and `source("setup.R")`, leaving 689, one short of the state the store was anchored on at `77988af`. All eighteen entries failed from the first of the two, fourteen on `invalid source range` and four on `stored selection is stale or not literal source text`, and the render that exposed it ran on the CHU machine three weeks of work later, exiting 0 as the filter guarantees. A uniform shift of minus one line restored eighteen of eighteen, and the delivered docx carried eighteen `w:comment` with the three marker kinds agreeing. The edit was made outside Positron, so the editor half never saw it: its own re-anchoring runs on `onDidChangeTextDocument` alone, and the restore pass that calls `Xe()` over every comment at load ends on `pushState` and persists nothing (read in the extension bundle the same day).

**A range spanning two source lines stops being fatal** when the literal is unique, which recovers the two points the import never filed for that reason. `test_a_selection_spanning_source_lines_is_named` had held the old behaviour on a fixture whose `selectedText` is unique in the source, so the fallback resolves it: that case now carries a literal the source does not carry, and `test_a_range_spanning_source_lines_resolves_on_its_unique_literal` pins the fallback a refused range falls back to.

That case does not reach the recovery it is named for, which the walkthrough of 2026-10-30 measured: it fabricates a two-line range over the single-line literal `simple anchor`, so what it proves is that a range the fast path refuses costs the comment nothing, not that a literal carrying a newline resolves. Such a literal has to be found with its newline on both sides, in the source that `source_occurrences` joins by lines and in the rendered block whose `SoftBreak` `BREAK_TEXT` reads as one, and changing that join to a space left the whole file green. `test_a_selection_spanning_two_source_lines_resolves_on_its_literal` is what closes it, over two fixture lines added for it and a stored selection spanning both, with `block_of` generalised to read a range of lines into the one block holding the `SoftBreak` at their join; the join mutation is red against it. The fast path refuses every multi-line range by construction, in `stored_range_text`, so the literal is the only route a reviewer's selection across a soft-wrapped sentence can take.

**The refusal a drift keeps, and the two stderr forms.** A refused comment keeps the `skipped Word comment` line, and the reason it carries is the range failure itself wherever the source no longer holds the literal at all, which is what lets `test_a_stale_selection_is_named` stand unchanged; a literal the source holds more than once is refused under a reason of its own, `stored range is stale and the selection is not unique in the source`, since the two point the author at different mistakes. A resolved drift writes `drifted Word comment … anchored on its unique source occurrence` instead, naming the range failure as its reason, and the three cases that pin the fallback assert the absence of the other form. All three were checked red on 2026-10-26 against a `selected_source_text` returning the range failure before the fallback, the rest of the suite staying green at 138.

**What it trades away.** The render stops reporting a drift as a loss, so nothing forces the store's ranges back into line. That costs little by measurement: the filter never reads them for placement, and the editor half re-anchors from `contextBefore` and `contextAfter` whenever `documentHash` disagrees, which a stale range does not prevent.

**The open point it leaves open, closed at the writer and not in force.** The corruption measured on 2026-10-24, where the editor half extended six ranges to the whole document and fabricated a `trackedChanges` entry whose `newText` was the document, was caught by the range check acting as an accidental guard: under the fallback those entries resolve on their intact `selectedText` and ship a balloon carrying the whole document through `transcript()`. Its guard went to the editor fork on 2026-10-31 (section « The first lot is three items, and the reader-side guard closes with it »), which no editor loads while the switch the user deferred that day is pending (the fork's `.claude/PLAN.md`), so until then nothing catches it.

## The other three places for that responsibility were each rejected on 2026-10-26

- **A `prek` hook validating the store before the commit.** It catches the drift earlier and catches the corruption too, which the fallback does not, but it lives in one consuming project where the filter serves every consumer, and it guards the commit rather than the delivery render.
- **The filter repairing the store.** Rewriting the corrected ranges into `.comments/collab-comments.json` during a render makes a read-only filter write a versioned file from whatever directory the render was launched in, and the store is the live anchoring data rather than a cache.
- **Keeping the hand shift**, which is what the section on the `filters:` line recorded as the fallback on 2026-10-24. The drift is then discovered at the next delivery render, which is where it was discovered, on another machine and three weeks late.

## The apostrophe form of the source costs the comment nothing, the comparator normalising both sides

Decision of 2026-10-26, approved and implemented the same day and cut into 1.7.3, in `smart_apostrophe()` and `rendered_needle()`, the three cases `test_a_stored_curly_literal_resolves_against_a_straight_source`, `test_a_straight_literal_resolves_against_the_curly_rendered_prose` and `test_both_forms_occurring_once_is_named_ambiguous` each checked red first.

The straight apostrophe and the typographic one become one character wherever the filter compares text, as its header block and the comment above `rendered_needle` state. Scope is the apostrophe alone, not the quotes, dashes or ellipses that Pandoc `smart` also rewrites.

**What decides it is that the source form carries no information.** Pandoc `smart` writes U+2019 whatever the source holds, measured on 2026-10-26 (`printf "l'os\n" | pandoc -f markdown -t plain` returns U+2019), so the two forms produce the same deliverable and the source form is a pure typing accident. The anchoring is the only consumer that can tell them apart, and it tells them apart by a literal `find` on both sides. Normalising at that boundary removes the failure where the alternatives detect it or forbid it.

**Both sides are needed, and the rendered half is not symmetric.** The rendered document is not uniformly typographic: measured on `eds-prise` on 2026-10-26, its report carries 495 U+2019 and 85 U+0027, the straight ones all inside tables, a `flextable` arriving as raw `{=openxml}` that never passes through `smart`. An imported entry therefore carries the Word form and a hand-written entry carries the source form, so a blanket rewrite of the needle would break a table-text anchor while a source-only normalisation would leave a hand-written entry at zero rendered occurrences. Choosing the needle per candidate covers both without touching a byte offset.

**The weakest assumption, and it is measured.** The pick is sound only while the rendered document never holds both forms of one literal exactly once. On the current render of `docs/csi/csi.qmd`, each of the six apostrophe-bearing literals of the seventeen-entry store occurs once under its stored form and zero times under its twin, so no entry is ambiguous. A tie is refused rather than resolved by preferring a form, which turns the day the assumption fails into the existing `selection is ambiguous in rendered document` line on stderr instead of a balloon on the wrong span. Where neither form occurs exactly once, the greater of the two counts is the one reported, so a selection the render carries twice under one spelling reads ambiguous rather than absent.

**What it recovers on the source side, measured the same day.** The seventeen stored literals each resolve exactly once against a copy of `docs/csi/csi.qmd` whose typographic apostrophes are all reverted to straight ones, which is the state a hand rewrite of a section produces today and the state that costs the anchor under the current comparator.

**What it trades away.** Three ways to break an anchor stay whole, a moved source line, a selection crossing a line break and a selection drifting onto a computed value, and the filter gains one more mechanism a reader has to know about. It buys the removal of the only one of the four that no discipline can prevent.

**The open point it leaves open.** Pandoc `smart` turns a straight apostrophe opening a word into U+2018 rather than U+2019, so a selection of that shape would normalise to the wrong twin. No document of the consumer carries it, French prose there quoting with guillemets, and the failure is an `occurrences == 0` line on stderr rather than a wrong anchor, so no guard is specified for it.

## The three other ways out were each rejected on 2026-10-26

- **Keeping the source in the typographic form**, which is the state `eds-prise` has held since the user normalised 461 apostrophes on 2026-10-23 under the guard of its root `panache.toml`. That guard is unidirectional by its own measurement: `smart = false` stops the formatter reverting the form and does nothing about a straight apostrophe typed afterwards, which breaks its span's anchor in silence. Every hand conversion is also a churn event that invalidates `documentHash` and the stored ranges, the situation in which the editor half corrupted six entries on 2026-10-24.
- **Emitting the typographic form at the keyboard**, by the `fr(oss)` layout, which maps it on `key <AC05>` at AltGr, or by arming a Compose key through `org.gnome.desktop.input-sources`'s `xkb-options`. It lives in a machine's settings rather than in any repository, so it does not reach the second machine that renders the same document, and it leaves the same silent failure on a single miss.
- **A linter on the straight apostrophe**, already rejected in `eds-prise`'s `DESIGN-INDEX.md` on 2026-10-23: it would bite on all the prose no comment anchors and stay mute on the three other ways to break an anchor. This decision does not revive it, removing the failure rather than reporting it.

The consuming project keeps its typographic source and its `smart = false` either way, decided on 2026-10-26: reverting 461 apostrophes across 222 lines of the written report would shift every stored range for a deliverable that does not change, and `eds-prise`'s `DESIGN-DOCX.md` holds an open point whose cheapest way out is that same typographic source.

## A float caption can carry a comment at post-quarto

Measured on 2026-10-24 on a throwaway `format: docx` document with a filter of its own at `post-quarto`. The caption of a cross-referenced table is reachable there as a `Plain` inside the float, which `Blocks:walk` visits, and a `comment-start` / `comment-end` pair placed on it survives Quarto's float renderer: the delivered docx holds one `w:comment`, its three marker kinds agreeing on the id, anchored on the caption text that Word shows as `Table 1: A measured caption`.

That is what decides whether a comment aimed at a caption can be anchored at all, and the answer is yes for one comment on one caption.

**Three disjoint selections in one caption work too, measured on 2026-10-24 on `eds-prise`.** Its register ranks 22, 23 and 24, store entries `53d41b72`, `23362bff` and `05861f2d`, share the caption of one `tbl-branche` chunk on three non-overlapping spans, `rewrite_block()` taking several candidates per block and refusing only those that overlap: the render exits 0 with no skip, the caption paragraph carries three `commentRangeStart`, and a real Word, 16.0.20430, shows the three balloons each on its own segment, two of the spans being contiguous. What the caption cost there was uniqueness, not the filter: no word-aligned triple exists in its 77 characters, three of the six boundaries falling inside a word.

## The licence follows the add-code-files pattern

The modification notice of `filters/collab-comments.LICENSE` is what a later patch has to keep current.

No licence header inside the `.lua`: no file in this repository carries one. The descriptive block it opens on is, under `rules/code.md`, the module's API documentation rather than a comment.

**Upstream's own inline comments are kept where the code they annotate survives.** They are load-bearing WHYs of the kind `filetree.lua` and `docx-caption.lua` already carry, and relocating a vendored author's rationale into this note would make the next upstream diff unreadable for no gain. New comments written here follow the same density rather than the bare minimum.

## What the adversarial walkthrough of 2026-10-26 kept and what it left

Fourteen findings on `filters/collab-comments.lua` and `tests/test_collab_comments.lua`, eight accepted and six noted. The eight are two on the filter's own diagnostics, the store refusals and the scalar metadata value below, four on test coverage, closed together by ten cases, and two simplifications. The five high-tier ones each carry an author's defense, a cross-model L1 verdict and a cross-provider L2 verdict, all five `valid`.

**Accepted on the filter's diagnostics**, pinned by `test_an_unparsable_store_is_named`, `test_a_store_carrying_no_comment_collection_is_named`, `test_a_store_holding_an_invalid_entry_names_that_entry` and `test_a_scalar_metadata_value_is_named_and_ignored`, each checked red first. A store refused in whole used to cost the whole export with an empty stderr, the one shape the delivery check cannot see; this is not the open point above, which is a schema-valid entry the editor half corrupted. `pandoc.json.decode` raises on nothing, returning `nil` on `{ not json`, on the empty string and on `[1,2` alike (seven payloads, 2026-10-26), so the `not ok` guard of the `pcall` was unreachable on its own and the condition carries `store == nil` beside it. A scalar `collab-comments:` value killed the render as a boolean or a number, never as a string, Lua strings carrying a metatable and indexing to nil.

**Six noted, each on a measurement, not to be re-flagged without an incident.**

- `rendered_needle` is asymmetric: the stored form occurring once against a twin occurring twice is refused, where the reverse anchors on the twin. Both have the same ambiguity structure. No occurrence in the store, which is typographic throughout.
- The counting view is not total over inline-only containers: `doc:walk` visits `Para`, `Plain` and `Header`, so a `title:`, a definition-list term, a `LineBlock` line and a table's short caption never count, and a selection occurring once in a paragraph and once in one of those reads unique. Measured on `csi.qmd`: zero line blocks, zero definition lists. `test_a_selection_landing_only_in_metadata_is_named` covers `MetaBlocks`, which the walk does reach, and not `MetaInlines`.
- `utf16_byte_index` calls `utf8.codepoint` unguarded, which raises on invalid UTF-8. Unreachable through a render: pandoc refuses to decode such a source before any filter runs.
- `comment.timestamp` reaches `w:date` validated as a string only, so a hand-written entry carrying a non-ISO timestamp would produce a package outside `ST_DateTime`. The seventeen store timestamps are ISO and the editor half writes ISO; what Word does with a bad one is untested, no install being reachable here.
- A `word_id` collision drops both comments rather than one. The hash is 31-bit FNV-1a over the id and the flattened transcript, so seventeen entries collide with probability around 7e-8, and no cheap fixture forces one.
- The walk that discovers the store climbs to the filesystem root rather than stopping at `quarto.project.directory`, so a `.comments/collab-comments.json` in any ancestor becomes the store and sets `root`. Bounding it would break a render outside a project, where that value is nil, for an incident that has never happened.

## A reply becomes a Word comment of its own, and the thread is closed by a post-zip step the consumer wires

Decision of 2026-10-27, approved in `/design` and implemented the same day. It replaces the flat `—— Reply · author · timestamp ——` body of `transcript()` with one Word comment per entry, nested under the comment it answers.

The decision is five calls, taken together:

1. The extension ships the post-zip tool, `_extensions/hebstr-doc/scripts/thread-docx-comments.py`, and the consuming project wires it as a `post-render` entry; what it writes is in its docstring.
2. Replies fan out. `trackedChanges` stay in the opening comment's body exactly as they are.
3. The parent relation is handed over by marker order at an identical anchor, the closing markers in opening order (the filter's header block).
4. `word_id` generalises per entry.
5. `w15:done` and `comment.resolved` are left as they are, the `Resolved` prefix included.

### Nothing between the writer and the zip can be reached from this repository, which is what splits the ownership

Pandoc 3.10 has no notion of the threading parts at all: `strings -a` over the bundled binary, counted by `grep -c`, returns zero lines holding `commentsExtended`, `commentsIds`, `paraIdParent`, `commentEx` or `durableId`, against seven holding `comments.xml` (2026-10-27). The method belongs in the claim, a count of matching lines and a count of occurrences differing here, seven against eight. No writer option and no `reference-doc` route can substitute, `w15:commentEx` keying on the `w14:paraId` of a comment's last paragraph and no AST construct setting a paragraph attribute. The extension's `at: post-render` entries are Lua stages before the writer, so the linkage can only be written by code that runs after the zip is closed, and Quarto's hook for that is the project's own `post-render`.

Shipping the tool here rather than writing it in the consumer is what keeps the OOXML half beside the harnesses that can test it, which is the argument that chose this repository for the fork in the first place (section « The fork lives in the docx filter family, because the nesting is outside the Lua gate »). `tools/build_template.py` is the precedent for building a docx package by rewriting its parts in python3, and `tests/docx-template.sh` for asserting on a rendered package in the same language.

### Marker order at an identical anchor is sound because the overlap guard refuses every other way to get one

The reason is in the docstring of `scripts/thread-docx-comments.py` and the comment on the overlap guard of `rewrite_block`, pinned by `test_two_distinct_comments_on_one_span_are_both_dropped_and_named`.

A sidecar beside the output was the alternative and costs more: no filter here writes a file, and the step would gain a path contract where it needs none. An encoding inside `w:id` was the other and spends the `word_id` provenance contract for the same result.

### Tracked changes are keystroke history, so fanning them out buys nothing

Measured on `eds-prise`'s store on 2026-10-27:

```
| Entries                 | Count |
| ----------------------- | ----- |
| comments                | 19    |
| comments with replies   | 10    |
| replies                 | 12    |
| trackedChanges          | 19    |
| resolved                | 0     |
```

The tracked changes are the editor half's record of the author's own typing: one comment carries seven successive versions of a single sentence, another holds `etenus par les d` becoming `etenus    par les d` and back. Fanning out every entry gives 50 balloons where 19 stand today, two thirds of them near-duplicate diffs; replies alone give 31. The same measurement is a second argument for the call: a corrupted entry of the kind the section « The open point it leaves open » describes would ship one oversized balloon per tracked change instead of one.

Zero resolved comments and a `show-resolved` defaulting to false are what leave call 5 unbuilt: nothing consumes a per-comment done flag, and the prefix keeps the behaviour it has.

### One part threads, and the order of the closing markers is what decides it

Measured on 2026-10-27 under Word 16.0.20527 on `ju-TP2`, five passes of `word-render --capture` on a hand-built docx, built from a pandoc 3.10 render of a probe carrying three comments on one span and a fourth alone. Captures under `.claude/screenshots/threads-stair1`, `-stair2`, `-stair4`, `-stair5` and `-stair6`, each run given its own `--out-dir` so none prunes another.

```
| Variant | Parts beside comments.xml          | Closing markers | Word shows                          |
| ------- | ---------------------------------- | --------------- | ----------------------------------- |
| 1       | commentsExtended                   | nested          | four flat cards, replies first      |
| 2       | commentsExtended + Ids             | nested          | four flat cards, replies first      |
| 4       | commentsExtended + Ids             | staggered       | one thread of three, control apart  |
| 5       | commentsExtended                   | staggered       | one thread of three, control apart  |
| 6       | none                               | staggered       | four flat cards, chronological      |
```

`commentsExtended.xml` plus a `w14:paraId` on the comment's last paragraph is the whole requirement: `commentsIds.xml` and `commentsExtensible.xml` change nothing, so the step writes one part, one content-type override and one relationship. Word opened every variant without a repair prompt.

**What the staircase actually found is a defect of the AST half.** Three `comment-start` spans sharing an offset emit their `commentRangeEnd` and `commentReference` in reverse, the innermost span closing first, and Word refuses to thread that document whatever parts accompany it. Word's own thread, read off `eds-prise`'s `2026-09-29_prise_csi_review.docx` the same day, staggers them instead: the parent's `commentRangeStart` precedes the reply's by one element and its `commentRangeEnd` and `commentReference` precede the reply's too. Emitting the closing markers in opening order is therefore a condition of the feature, and it is reachable from the filter, which decides the order it appends them in.

**The degradation path is the better one.** With the staggered order and no part added, which is what a consumer who has not wired the step receives, the entries read as four separate comments in chronological order, each under its own author. Under the nested order they come out replies first, which is how variants 1 and 2 read.

**LibreOffice agreed on the part and said nothing about the order**, which is `rules/docx.md`'s rule met in the field: it re-emitted the thread from variant 1, the one Word refuses, so it was good for confirming the hand-built part is well formed and worthless for the question that mattered.

### The four other places for that responsibility were each rejected on 2026-10-27

- **The consuming project owning the step**, as a docx branch of its `qmd-postrender.R`. The OOXML code then sits where no test of this repository reaches it, a second DOCX consumer copies it, and CI can never run it.
- **The fan-out alone, with no linkage anywhere.** It is the first half of the decision either way, so as an approach it is shipping half: bubbles carry their own author and date and no nesting, which is the request.
- **Keeping the flat transcript.** It is not a covered need: no AST route reaches Word threading.
- **A project type contributed by the extension.** `contributes: project:` does carry `post-render` into the merged project config (`resolveProjectExtension`, verified 2026-10-27), which would remove the consumer's wiring, but it costs the consumer's project type, only the first matching extension wins, the contributed path is not rebased against the extension directory, and it collides with route A of the reopened shortcodes item, which wants hebstr-doc to contribute the book project type.

### Word threads a package this chain produced, read on the consumer's own report

Measured on 2026-10-28 on `eds-prise`, which is where the user put this pass ahead of the release rather than after it, `docs/csi/csi.qmd` being the only surface carrying real threads.
The route was a hand-synced install of this tree over its single `_extensions/hebstr/hebstr-doc/`, `diff -r` then silent, and a `post-render` list of two, that project's `qmd-postrender.R` followed by `_extensions/hebstr/hebstr-doc/scripts/thread-docx-comments.py`.
**Only the install is temporary**, and `quarto update` replaces it once the release lands; the `post-render` entry is the permanent wiring the README asks a consuming project for, `quarto update` rewriting the extension directory and never `_quarto.yml`, so removing it at the release would drop the threading in silence. An earlier wording of this paragraph called both temporary.

The chain half first, on a store of 19 comments carrying 12 replies under 10 of them, one comment carrying three.
The render exits 0 and the filter writes no `[collab-comments]` line of any form, so no skip, no drift and no refusal of the store; the step writes `31 comments, 12 threaded under 10`.
The package carries 31 `w:comment` under 31 distinct ids, `commentRangeStart`, `commentRangeEnd` and `commentReference` each 31 and each carrying exactly that id set, and `commentsExtended.xml` holding 31 `w15:commentEx` of which 12 carry a `w15:paraIdParent` over 10 distinct roots, with its content-type override and its relationship written. `tools/check-docx.R` is green on it.

**What Word adds is the only thing the staircase could not**: it numbers the balloons itself, and it numbers them as threads.
`word-render --capture` on `ju-TP2`, Word 16.0.20527, 45 pages counted and 45 brought back, every declared family installed, no black capture.
Nineteen roots run 1 to 19 with no gap, one per store comment, and each reply carries its parent's number under an `R` suffix, `4R2`, `6R2`, `7R2`, `9R2`, `9R3`, `9R4`, `10R2`, `15R2`, `16R2`, `17R2`, `18R2` and `19R2`.
The three replies of comment 9 therefore come out `R2` to `R4` where a package Word refused to thread would have numbered them 10, 11 and 12 and pushed every later root up by three, which is what makes the root numbering the discriminating reading rather than the balloon count.
They are drawn under their parent as well as numbered from it, their leader lines converging on its own span.

Two properties of the calls read off the same captures. The tracked changes stay in the opening comment's body and no reply carries one, read on four comments, one of which holds six successive versions of a single clause: call 2 is what keeps those six out of balloons of their own. And a balloon reads `Commented [9]:` rather than carrying the reviewer's initials, pandoc writing no `w:initials`, which the pass of 2026-10-24 had already measured on the flat form and which the fan-out does not change.

Word laid out and paginated the whole package, which a blocking repair prompt would have prevented; the capture driver hides a Word dialog rather than naming it, so that open is what the absence of a prompt is read from and no line of output asserts it.

### What stays open

- Whether a comment of several paragraphs keys on its last paragraph as the native file does. The probe carried one paragraph per comment, where `literal_inlines` writes a `LineBreak` rather than a second paragraph, so the question is open only for a body shape the filter does not currently produce. The script keys on the last `w:p` either way, which is what Word writes.
- The test harness for the OOXML half, now halved. No render of this repository exercises `collab-comments` at all, `example.qmd` carrying no `collab-comments` metadata and no probe carrying a store; a further render probe on the model of `tests/docx-template.sh` would have to stage a `.comments/collab-comments.json` in its work directory beside its `.qmd`, and its shape is undecided. The script's own half is covered since 2026-10-27 by `tests/thread-docx.py`, which needs no render at all: it builds its own packages and asserts twenty points, and each of the six fixes of the walkthrough below was checked red against a mutated copy of the script before being counted green.

## What the walkthrough of 2026-10-27 on the threading script kept and what it left

`/audit:walkthrough _extensions/hebstr-doc/scripts/thread-docx-comments.py --reviewer posit-dev:critical-code-reviewer --auto`, seventeen findings: six accepted, one rejected, ten noted. The six are pinned by `tests/thread-docx.py`, each checked red first against a mutated copy of the script.

Accepted: the six fixes are in the script (its docstring covers the `commentsIds.xml` refusal), listed in the memory `feedback_review_severity_hebstr_doc`. Measured for the refusal of a package Word already threaded: `word/commentsIds.xml`, its key, was present on 2026-10-27 in `eds-prise`'s `docs/csi/review/2026-09-29_prise_csi_review.docx` (absent from disk on 2026-12-12) alongside `commentsExtensible.xml` and written by neither pandoc nor this script. A failure on one output now names itself on stderr and the loop goes on to the next, exiting 0, the posture `collab-comments.lua` holds.

Rejected. `taken` seeding itself from `comments.xml` alone cannot produce a collision in this pipeline: `w15:paraIdParent` resolves only among the paragraphs of `comments.xml`, `document.xml` carries no `w14:paraId` here and the script never writes one there, and the Word-saved package that would carry them is now refused outright.

Noted, each on a measurement. `minidom` writes a tab, LF or CR raw inside an attribute value and the next parse collapses it, measured on `w:author="Ada&#10;Lovelace&#9;X"` coming back `'Ada Lovelace X'`; the store holds 100 `author`, `initials` and `timestamp` values and none carries such a character. `temporary.replace` does not carry the original file mode, 0640 becoming 0664, on a render artefact in a single-user tree. `roots` counts a parent absent from `identifiers` where `threaded` requires it, so the summary line can read `0 threaded under 1`, which needs a comment carrying no paragraph. The `getElementsByTagName` fallback of `paragraph_ids` takes the last descendant `w:p`, a cell paragraph for a comment body ending on a table, a shape the filter does not write. A `w:comment` with no `w:p` is dropped without a word and its reply becomes a thread root: ECMA-376 allows zero block-level children there, so the shape is schema-valid, and the cross-provider verdict of 2026-10-27 is what established that against the intra-family reading, but no producer and no measured file carries it. `ensure_relationship` matches `Type` and `Target` exactly, so a target written `/word/commentsExtended.xml` would be duplicated, which neither producer writes. `prefix_for` returns `""` for a default binding and `ensure_prefix` reads that as absent, which no caller turns into a wrong result, `thread()` refusing on it for `W_NS` and the surplus prefixed declaration being valid, indeed required, for `mc:Ignorable`. The run-adjacency inference fails to nothing rather than to an error, and the script receives nothing from the filter to compare against, so no guard is specifiable; what the finding really names is the coverage now in place.

Do not re-flag these without a real incident.

## A URL in a comment arrives clickable as a Word field, which needs no relationship at all

Decision of 2026-10-30, designed, approved and implemented the same day, under `## [Unreleased]`.

`literal_inlines()` emits, for a whitespace-delimited token pandoc reads as a bare URI, a `RawInline` of `openxml` carrying a `w:fldSimple` whose instruction is `HYPERLINK` and whose result is a run styled `Hyperlink`, in place of the `Str` it writes today. Nothing else moves: no relationship, no new part, no post-zip work, no change to `scripts/thread-docx-comments.py`, and nothing new for a consuming project to wire.

The defect it closes was measured on `eds-prise` on 2026-10-30: `docs/plan/snds/2026-10-04_prise_plan-snds.docx`, rendered by this extension at 1.9.0, carries zero `w:hyperlink` in `word/comments.xml` and no `word/_rels/comments.xml.rels`, and the body of that document carries no hyperlink either, the references having left its prose on 2026-10-29. The store holds **eight** URLs, not nine, counted over `text`, `replies` and `trackedChanges` of its 28 entries, each one a whole whitespace-delimited token preceded by `: ` and followed by a newline or ending the body.

### What decides it is that pandoc shares one relationship id between a body link and a comment link

A `Link` inside a `comment-start` span is written as `<w:hyperlink r:id="...">` inside `comments.xml` while its relationship goes to `word/_rels/document.xml.rels`, where an id cited from another part cannot resolve, OPC scoping relationships per part. That is `jgm/pandoc#6743`, open since 2020-10-13 and unfixed in the pandoc 3.10 that Quarto 1.10.19 bundles.

The repair this route needs is worse than it looks, and the measurement of 2026-10-30 is what shows it: pandoc deduplicates external link relationships by URL across the whole document, so one URL cited both in the prose and in a comment carries a **single** `rId`. Moving that relationship into `comments.xml.rels` would therefore break the body link, and the entry left in `document.xml.rels` is load-bearing rather than residual, which the obvious reading of a copied relationship gets backwards. Only a copy is correct, and a copy is a rule to document and to test.

The field route sidesteps all of it: a `HYPERLINK` instruction carries the URL inside the part that cites it, so no relationship exists to resolve and no `.rels` part is involved.

### The field survives the writer and the only local engine, and the threading step ignores it

Three measurements of 2026-10-30, on a throwaway probe carrying one comment per route:

- the raw `w:fldSimple` reaches `word/comments.xml` verbatim, pandoc's docx writer emitting a `RawInline` of `openxml` inside a comment body as it does anywhere else, and `w:fldSimple` is legal where the writer puts the body's inlines, inside a `w:p`;
- LibreOffice resolves it to a `text:a xlink:href` **inside the annotation**, where both comments taking the `w:hyperlink` route lose their link entirely, only the body link surviving. That settles nothing about Word, per `rules/docx.md`, and it does confirm the field is well formed and that the missing piece of the other route is the `.rels` part;
- `scripts/thread-docx-comments.py` passes the field through untouched, reporting `3 comments, 0 threaded under 0` with the `w:fldSimple` kept, three `w14:paraId` written and the extended part created. The script needs no change, `paragraph_ids` keying on the comment's last `w:p` whatever its runs hold.

`template.dotx` defines the `Hyperlink` character style, blue and underlined, so the field's result run reads exactly as a pandoc-written hyperlink does.

### The one raw OOXML inline follows this repository's own idiom

`docx-cell-paragraph.lua` already concatenates raw OOXML into the output from a filter, for the same reason: Word requires something the AST cannot express. `docx-caption.lua` reads a raw `<w:pPr>` that Quarto writes. Raw OOXML in a docx filter is this repository's idiom rather than an import, which is the reference point this decision reaches in the cascade.

The comment body stops being pure AST, and that costs nothing here: the HTML branch of the fork was dropped at the fork, and the filter is wired under `docx:` alone.

### The URL grammar is delegated to pandoc, the boundary included

The token is read as `markdown+autolink_bare_uris-smart` and accepted only when the result is exactly one `Para` made of an optional `Str` prefix, one `Link` whose content equals its target, and an optional `Str` suffix, whose concatenation gives the token back byte for byte. Anything else leaves the original `Str` standing, which is what keeps the markdown reading from substituting formatting: the decision not to read a comment body as markdown is unchanged, the backticks, guillemets and underscores of `CR_OK`, `DPN_QLF` and `STA_ETA` being exactly what the literal filter exists to leave alone.

Measured on twelve token shapes on 2026-10-30: pandoc detaches a trailing `.`, `,`, `)` **and `»`**, handles `(url)`, `voir:url` and `?b=1&c=2`, and leaves `CR_OK`, a backticked token and `www.x.test/a` untouched, that last one carrying no scheme. Delegating therefore covers the French prose boundary that a hand-written trailing-punctuation list would have had to enumerate, which is what `feedback_no_literal_matching_on_natural_language` argues for at a boundary between a formal token and natural language. A prefilter on the presence of a scheme keeps the cost at one `pandoc.read` per candidate rather than per word, eight calls on the store as it stands.

`filetree.lua` is the precedent: one sidecar read by a raw parser for every key but `paths`, and by `pandoc.read` for `paths`, where Markdown is the point.

`w:fldSimple` is chosen over the `w:fldChar` begin/separate/end triplet. Both are valid; the first is one element.

### The weakest assumption is Word's own, and it fails to plain text

Whether Word honours a `w:fldSimple HYPERLINK` inside a comment body, and renders it clickable with no field update, is **untested**: no Word install is reachable here and `rules/docx.md` forbids reading the LibreOffice result as a Word claim. If it fails, the text still reads and the package still opens, which is the posture this filter family holds throughout.

Validation owed, and it is to join the Word-reading debt of the 2026-10-29 entry of [PLAN-DEFERRED.md](../plan/PLAN-DEFERRED.md), behind its point (a), where the implementation pass writes it, that entry carrying nothing on the field today: a render of `plan-snds.qmd` in `eds-prise`, then `word-render --capture` on `ju-TP2`. The capture is only half the answer, and deliberately so: it shows the blue underlined result rather than a field code, where a click is an interaction that needs the document opened by hand, exactly the limit that entry's point (b) already names.

The asymmetry with the rejected route is what carried the call: a repair prompt is capture-visible, Word not paginating a package it refuses, while a field Word ignores is invisible to a capture and costs nothing.

### The test lands in the luaunit suite, the render half being unreachable here

A case in `tests/test_collab_comments.lua` on the body that produces the field and on the tokens that stay `Str`, delivered as `test_a_url_in_the_body_becomes_a_hyperlink_field` and red first on the field count against the filter that only wrote `Str`. Not in `tests/thread-docx.py`, which the brief proposed: under this decision the script has nothing new to prove, and the measurement above is what establishes that. No render of this repository exercises `collab-comments` at all, which the `### What stays open` of the section « A reply becomes a Word comment of its own, and the thread is closed by a post-zip step the consumer wires » already records.

The walkthrough of 2026-10-30 found four mutations of the promotion green against the case as first delivered (the suffix branch deleted, the prefix branch deleted, both rejection guards weakened, every field appended at the end of the body): its one promoted token carried no surrounding punctuation, so neither branch ran and no token reached either guard. Each mutation is now red on the case meant to catch it, among `test_a_url_in_the_body_becomes_a_hyperlink_field` (one ordered shape over the whole body through `body_shape`), `test_an_angle_bracketed_url_stays_text` and `test_a_url_whose_target_is_percent_encoded_stays_text`.

Those last two also settle which guard does the work, measured the same day: with the byte-equality check against the token deleted and the content/target check kept, only `test_an_angle_bracketed_url_stays_text` goes red, pandoc stripping the delimiters of `<https://x.test/a>` from the content as well as from the target, so that check passes it and the field would ship a body the reviewer did not write. With the content/target check deleted and the byte-equality one kept, all 41 cases of the file stay green: for every shape reachable here the byte-equality check already refuses what it would have refused, `https://x.test/a"b` arriving with a percent-encoded target that no longer matches the token either. The content/target check is therefore subsumed rather than load-bearing, and it stays as the cheaper refusal of the two; what a future edit may not drop is the byte-equality one.

### The three other routes were each rejected on 2026-10-30

- **`pandoc.Link` in the filter, with the post-zip step copying the cited relationships into `word/_rels/comments.xml.rels`.** It makes the link conditional on a step the consumer wires, so the extension can produce a package Word wants to repair, on a deliverable already sent. `scripts/thread-docx-comments.py` would stop being optional, the README and a warning path would have to say so, and the relationship would have to be copied rather than moved, by the deduplication measured above.
- **The post-zip step doing both halves**, rewriting the `w:t` runs of `comments.xml` into `w:hyperlink` elements and writing the `.rels` part. It degrades exactly as today when the step is absent, and it lands where `tests/thread-docx.py` tests without a render, which is the argument that put the script here in the first place. It costs run surgery and a URL grammar in Python, some sixty lines against ten, with nothing to delegate the boundary to.
- **Doing nothing.** Eight URLs are then clickable nowhere in the only deliverable that carries them, and no existing mechanism covers it.

### What stays open on the URL field

- Whether Word honours the field at all, above. The pass owes a second check beside it, raised by the walkthrough of 2026-10-30: `template.dotx` carries `w:updateFields w:val="true"`, so Word offers to update every field on open and the new `w:fldSimple` is one of them, while the field's result run is the only place the displayed URL text lives. Open the document, accept the update, and confirm the balloon still shows the styled URL rather than an empty run.
- **A backslash in the URL reaches the field instruction verbatim.** `https://x.test/a\b` keeps `target == content == token`, measured on 2026-10-30, so it promotes and the instruction comes out `HYPERLINK "https://x.test/a\b"`, where Word reads `\` as the switch introducer inside a field instruction: the address can lose characters while the result run still reads correctly, which is a link that looks right and goes elsewhere. Zero occurrence in the store, so this is noted rather than fixed, by the stop rule of `feedback_review_severity_heuristic_code`. The remedy if an incident ever arrives is one more condition beside the byte-equality guard, `link.target:find("\\", 1, true)` returning nil, and it costs nothing else.
- **A run of whitespace collapses to one `Space`.** Several spaces and a tab both come out as a single `pandoc.Space()`, so an indented or double-spaced reviewer comment loses its shape in the balloon while the filter's own header calls the body literal. Pre-existing from the fork rather than new with the field, and the fix is a `w:t xml:space="preserve"` run rather than an inline, which is larger than the payoff on a store whose bodies are prose.
- A bare `www.` token is left as text, pandoc autolinking only a URI carrying a scheme. Zero occurrence in the store, so no rule is specified for it.
- The field is emitted in a reply's body and in a tracked-change body too, every text path going through `literal_inlines`. Uniform by construction rather than by decision, and no store entry carries a URL in either today.

## The luaunit cases read their AST from one fixture source

`tests/test_collab_comments.lua` writes one source, `LINES`, and derives both halves of a case from it: `range_of` computes the stored range from the selected text, so no offset is written by hand, and `block_of` reads the AST with `pandoc.read` from the fixture lines themselves, so the stored literal and the rendered inlines cannot drift apart (a bold line arrives as `Strong`, a citing line as `Cite`, a bullet line as a `BulletList`).
The source holds no quotes: `pandoc.read` applies `smart`, and the one text view renders a `Quoted` without the quote characters, so a selection holding one would match nothing.
The one line carrying a straight apostrophe is there for that divergence, which the three cases of the section on the apostrophe form are about.
`verbatim_block` builds that line from `Str` and `Space` alone, the state a raw table block arrives in since `smart` never runs on it, so `test_both_forms_occurring_once_is_named_ambiguous` holds both forms in one document.
Each case gets a temporary directory of its own in `run`, the filter reading the store and the source from disk by path: the cases differ by their store alone, and an isolated store cannot make another case's selection ambiguous.
`text_without_markers` compares the rendered text with the marker bodies taken out, the one assertion where a rewrite splitting a `Str` on the wrong byte shows.

## The editor half is to be forked too, as a VSIX that no gallery carries

Decision of 2026-10-31, approved in `/design` and **implemented the same day, its install then deferred**: the fork lives at `~/Documents/packages/collab-comments`, its own `.claude/PLAN.md` carrying its live state and its `.claude/DEFERRED.md` the upstream pull request, while each editor keeps loading upstream until the user calls the switch. It overturns « Patching the editor half » of the `## Rejected` list below, decided on 2026-10-24 on two grounds: a VSIX fork is a machine-local artefact no repository of the user's versions, and it recovers only 6 of the 11 never-imported points where a hand-written store entry recovers each of them. The coverage reading still holds and is no longer what decides; the first ground is answered by the fork becoming a repository of the user's like any other.

`MikeLydeamore/collab-comments` is to be forked on GitHub as `hebstr/collab-comments` and cloned to `~/Documents/packages/collab-comments`, with `publisher` and `displayName` the only manifest fields changed. Upstream `main` is the `v1.1.0` tag itself (`fb24c61`, measured 2026-10-31), the tag the Lua fork already tracks, so both halves of this tool start aligned on one upstream point. Distribution is a local VSIX installed per profile, with no OpenVSX listing.

The repository and the package keep the upstream name, against the naming convention of the two editor extensions already here, for the reason the section « The fork lives in the docx filter family » gives for keeping `collab-comments.lua`: diffability against the tracked tag is the point, and `publisher: hebstr` already makes the extension id distinct. `displayName: "Collab Comments (hebstr)"` is what tells the two apart in the extensions list.

### The repository is its own because one tag cannot version two channels

The release procedure of this repository was, until 2026-12-14 (versionary since, DESIGN-RELEASE.md), one annotated `v*` tag per release, and `release.yml` failed when `CHANGELOG.md` carried no non-empty section matching that tag. A second artifact with its own cadence and its own channel cannot be versioned by the same tag. Two mechanical costs sit beside that one: `vsce` reads its manifest at the package root, where this root `package.json` pins the CSS gate toolchain, and `quarto add <owner>/<repo>` fetches the whole repository tarball, so every consumer of the theme would download the TypeScript source.

### The distribution follows `quarto-cell-options`, not `material-night-purple`

Both precedents are the user's own editor extensions under `~/Documents/packages/`, and they take opposite routes. `material-night-purple` is published to OpenVSX under the verified `hebstr` namespace (1.2.2, published 2026-03-16, 3212 downloads, measured 2026-10-31) and installs from the gallery. `quarto-cell-options` is published nowhere: its `install.sh` runs `vsce package` and then `positron --profile hebstr-positron --install-extension --force`, and `hebstr.quarto-cell-options` 1.0.0 carries `metadata.source: "vsix"` in the profile registry and appears in no other.

The second is the model here. A fork of a live upstream listed under one's own namespace is a competing listing with no second consumer to serve, and a publish obliges a version bump and a changelog section per local fix, where the point of the fork is to carry small patches quickly.

**Both editors are a requirement, added on 2026-10-31, and the VSIX route is what serves it cheaply.** The two editors read two different galleries: Positron's `product.json` points at `https://p3m.dev/openvsx/latest/vscode/gallery`, a Posit mirror of OpenVSX, and VS Code 1.144.0's at `https://marketplace.visualstudio.com/_apis/public/gallery`. A publish therefore has to happen twice, on OpenVSX and on the Microsoft Marketplace, with a second account and a second token, and the Positron half arrives through a mirror's own lag. One `.vsix` installs into both instead, upstream's `engines.vscode: ^1.85.0` clearing VS Code 1.144.0 and Positron's 1.134.0 base alike, so `install.sh` carries one `positron --profile` line and one `code` line. The per-profile registry rule holds on both editors, so each line names the profile actually in use rather than relying on a default. The asymmetry carries the call: publishing stays available at any time, the namespace being verified, `ovsx` 0.10.9 and `vsce` 3.7.1 being installed, and `hebstr/collab-comments` being free on OpenVSX (404, measured 2026-10-31), where an unpublish does not.

**The measured VSIX trap does not apply, and the reason is the id.** `reference_positron_extension_registries` records a VSIX install over a gallery-installed extension breaking it for the custom profile, measured on `posit.air-vscode` 0.30.0. That is one id installed twice; `hebstr.collab-comments` and `michaellydeamore.collab-comments` are two. What the memory prescribes as the fix, a per-profile install, is what `install.sh` does by construction. The cost the precedent already pays: a `.code-profile` import cannot restore a VSIX extension, so `install.sh` is the reinstall route.

### Upstream is tracked by a fetch and a merge, never by `gh repo sync`

The fork keeps receiving upstream's source, and it is a hand operation rather than a subscription. `gh repo sync` is the wrong tool for a fork carrying patches: its own help states it updates the destination branch from the parent's default branch « so they are equal », by fast forward unless `--force`, « then the two branches will be synced using a hard reset ». A `main` carrying local commits is not fast-forwardable, so the command refuses, and `--force` discards the fork. The route is `git fetch upstream --tags` and a merge of the new tag, upstream publishing tags (`v1.1.0` today, which is `main` itself) and both halves of this tool tracking one.

A merge conflicts exactly where the patch lives, the colour keys in `activate()`, the relocation decision in `anchors.ts` and the manifest, so the implementation keeps one commit per item of the lot and names it, which is what makes a later conflict readable. The installed extension receives nothing at all: a local VSIX is updated by rebuilding it, which is the property that stops an update wiping the patch.

### The guard belongs to the relocation decision, not to the context search

The corruption of 2026-10-24 is identifiable in the upstream source, read on 2026-10-31. In `handleDocumentChange`, a tracked change is recorded when the located confidence is `context`, or when it is `position` and the change touched the stored range. `transformRange` maps any range contained in a single full-document replacement onto the whole document, its start taking the change's start and its end the inserted end; the context search then fails or is skipped under `preferRange`, and `captureAnchor(text, 0, text.length)` writes the document as `selectedText` with the stored selection as `previousText`. That is exactly the shape measured, and a formatter edit arriving as one full-range replacement is the trigger, which fits « the document had been reformatted by panache in the same minute, no line moving ».

The context search cannot be the path: `MAX_CONTEXT_GAP` caps a context match at 10 000 characters, well under the entries measured. So the guard goes on the acceptance of a relocation, which means lifting that decision out of `handleDocumentChange` into `anchors.ts`, where upstream's `node --test` suite reaches it, and refusing both to widen `selectedText` and to record a tracked change on a span that dwarfs the stored one.

**The weakest assumption, and it stays unfalsified rather than confirmed.** The real artefact is unrecoverable: the consumer's `.comments/collab-comments.json` has 19 revisions in git and the largest is 32 KB, so the 1.33 MB state was never committed (measured 2026-10-31). The guard is therefore measured only against a synthetic reproduction of the path above, built the same day as `refuses a relocation that swallows the whole document` in `src/anchors.test.ts`: it rebuilds what `handleDocumentChange` does with a single full-document replacement and shows the three steps of the corruption, the provisional range spanning the document, `locateAnchor` returning it at `position` confidence under `preferRange`, and `captureAnchor` on that span yielding the document itself, those three being green against the unguarded decision while the refusal was red. Were the true trigger something else, the guard ships as an unmeasured bound and the fork rests on the colour keys and the tracked-change control alone.

### The schema needs no mechanism, both checks ignoring an unknown key

`isComment` in upstream's `src/model.ts` and `valid_comment` in `filters/collab-comments.lua` both validate the keys they name and ignore every other one (read 2026-10-31), the editor writes the store and the filter only reads it, and both halves track `v1.1.0`. Alignment is therefore a convention and not a mechanism: a field the filter must read is one coordinated pass, this note stays the schema's holder, and the filter side pins such a field through the `store_json` harness of `tests/test_collab_comments.lua`.

A shared JSON fixture read by both suites was rejected on that reading: that harness derives each stored range from the source text precisely so no offset is written by hand, and a committed store file would reintroduce the hand-written offsets it exists to avoid.

**The upstream package name is kept, and what forbids a side-by-side install is the contribution ids rather than the name.** An extension's identity is `publisher.name`, so `hebstr.collab-comments` and `michaellydeamore.collab-comments` are two extensions and two folders. What they would share is everything `contributes:` declares: twelve `comment-tracker.*` command ids, the `comment-tracker-container` view container with its `commentTrackerView` and `commentTrackerReviewPanel` views, and the two `commentTracker.*` settings keys (read in the installed manifest, 2026-10-31). The typings shipped with VS Code 1.144.0 settle the first: « Registering a command with an existing command identifier twice will cause an error », so the second extension to activate fails. `CommentRepository.save()` adds the data half, returning `conflict` whenever the file on disk differs from the copy it last read.

Both are one constraint rather than two, and it is already the decision's: the fork and upstream are never installed at once, the install sequence opening on the two uninstalls that `reference_positron_extension_registries` prescribes, which also take the patched upstream folder away. Renaming the ids to allow a side-by-side install was weighed on 2026-10-31 and rejected: it spends the diffability the kept name buys, over seventeen ids and their call sites, to serve a comparison that uninstalling and reinstalling also serves.

### The first lot is three items, and the reader-side guard closes with it

The two decorations become `contributes.colors` keys consumed as a `ThemeColor`, which moves the blue into profile settings that survive every rebuild of the fork. The relocation guard lands as above. A `recordTrackedChanges` setting defaults to `true`, so the fork stays upstream-shaped and the patch stays offerable as a pull request, and a command clears the records already stored, which is the sweep of 19 records across 8 entries run by hand on 2026-10-28.

**The transcript guard of 2026-10-26 closes at the writer rather than in the filter**, decided with the user on 2026-10-31. With the corruption removed at its producer, a bound on the transcript in `collab-comments.lua` has no consumer left while one machine writes the store. The reopening trigger is a second machine editing a store without the fork installed.

### What the implementation settled, and where the rest is tracked

The as-built `decideRelocation` is described in the fork's own `.claude/PLAN.md`. Its bound only ever bites where both the exact-text and the context search have already failed: a formatter edit that leaves the text around a selection intact still re-anchors on context, which is why an ordinary external rewrite is not caught by it.

What the first lot leaves open is tracked in the fork's `.claude/PLAN.md`, the upstream pull request in its `.claude/DEFERRED.md`. Two of those items carry a constraint this note owns. **Persisting the load-time re-anchor** reopens the decision of 2026-10-26, which deliberately made a drift a diagnostic rather than a repair, and it was only ever safe once the guard was in. **Following a rename** is justified by the orphaning of all 28 entries on 2026-10-30, and it writes the store on its own, so it lands behind that same guard.

### The hand patch, and what replaces its deferred row

The hand patch on the installed upstream 1.1.0 holds while the switch stays deferred. Which half is installed, the measured `rgba()` values and the fact that a gallery reinstall at the same version keeps the patch are in the memory `reference_collab_comments_highlight_color`; the machine state is the 2026-10-31 row of `~/dotfiles/.agents/plan/PLAN-DEFERRED.md`.

### The three other places for that responsibility were each rejected on 2026-10-31

- **The fork inside this repository, beside the Lua fork.** The release mechanism disqualifies it, above, and `vsce` and `quarto add` each add a cost of their own.
- **A dotfiles script re-applying the bundle literal after each update.** It mechanises the colour and reaches nothing else: the guard and the tracked-change control are source changes to compiled TypeScript, not a literal a `sed` can find.
- **An OpenVSX publish under the `hebstr` namespace.** Available and not taken, above; the asymmetry between a later publish and a later unpublish is what settles it.

## Rejected

- **The nested `_extensions/` placement.** Outside `.styluaignore` and `.luarc.json`'s `ignoreDir`, therefore outside the formatter and the type checker. See above.
- **A rename to `docx-comments.lua`.** Consistent with the docx prefix convention, inconsistent with diffing against `v1.1.0` and with the name the store, the editor half and the metadata key already share.
- **Carrying the HTML export and the preview bridge.** Neither is asked for, both were measured by the md-nesrine bench of 2026-09-07, and the HTML dependency would break at the move.
- **Patching the editor half**, rejected on 2026-10-24 and **overturned on 2026-10-31**: its two grounds and their fate are in the section « The editor half is to be forked too, as a VSIX that no gallery carries ».
- **Treating an unknown inline type as an opaque run.** It would make the filter silent on a pandoc release that adds one, where refusing the block names it as a skip. The refusal costs the paragraph, which is the behaviour upstream has for every container.
