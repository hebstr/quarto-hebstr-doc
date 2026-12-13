# A callout comes out of Word as plain body text

## A callout stops being a table, and its title stops being a heading

Decided with the user on 2026-10-29 in `/design` and implemented the same day, cut as `1.9.0`.

A new `filters/docx-callout-flatten.lua`, wired `at: pre-quarto` under the `docx:` block of `_extension.yml` alone, handles Quarto's `Callout` extended-AST node and returns the title as a `Para` of `Strong` inlines followed by the callout's own content blocks, so Quarto's `calloutDocx` renderer never runs and no `w:tbl` is ever built.
Five calls make up the decision:

- the filter lives in this extension rather than in a consumer, on the precedent of `docx-layout-flatten.lua`;
- it works on the `Callout` node, so the heading authored inside the div comes back as a body paragraph and leaves the outline, the section numbering and the table of contents;
- it is unconditional, with no metadata opt-in;
- a callout carrying an identifier is left as the table Quarto builds, so a cross-reference to it keeps working;
- the title paragraph keeps the bold Quarto already writes on it, which is the whole of the weight the request left in place.

HTML keeps the callouts it has, the filter being wired under `docx:` alone and guarded on the format besides, as `docx-layout-flatten.lua` is.

## The title cannot stay a heading at this stage, and keeping it would cost a page

`resolveHeadingCaption` in Quarto's `filters/main.lua` removes the heading from the callout's content and hands back its inlines alone, dropping the level and the attributes.
By the time the `Callout` node exists there is no heading left to keep, so the only route that could preserve one is a stage before Quarto's own callout parse, which is the rejected `pre-ast` approach below.

What that route would have delivered is worse than neutral.
`template.dotx` gives `Heading1` a `pageBreakBefore` and an `outlineLvl` of 0 (read on 2026-10-29), so the one level-1 callout title of the consumer's thirteen would open its own page, take a section number and enter the table of contents, and the twelve level-3 titles would each take a number and a TOC entry under `toc-depth: 4`.

## What a flattened callout costs the reader

A callout with no body becomes a lone bold paragraph with nothing left marking it as an aside.
Ten of the thirteen callouts of `eds-prise` are in that case, over `docs/csi/csi.qmd` (3), `docs/snds/snds-plan.qmd` (1) and `docs/annot/annot-doc.qmd` (9), all thirteen titled by a heading, twelve at level 3 and one at level 1.
Those figures are a measurement of 2026-10-29 taken at `ea892b9` of that repository.
That is the cost the request accepts.

Dropping the bold as well was weighed on 2026-10-29 and rejected: it is the only thing left distinguishing those ten titles from the sentence above them, and the request kept the weight as it stood.

The sharper cost is not the one this section predicted, and it was read in the consumer's own output on 2026-10-29, after the release, by the session that took the delivery. A lone flattened title competes with whatever idiom the document already uses for a bold lead, which is a reading risk one paragraph at a time. **Consecutive callouts lose their boundaries altogether**: four in a row on one page of `annot-doc.qmd` came out as five consecutive all-bold `Body Text` paragraphs separated by 6 pt, the fifth being the last one's own bold body, with nothing marking where one aside ends and the next begins. Four boxes became one undifferentiated bold block, where a heading would have taken 12 pt. The failure mode to carry is therefore "consecutive asides lose their boundaries", not "a title reads as a heading". A callout carrying a body reads correctly in that same document, which is what makes the editorial remedy (give a bodyless callout a body, or demote it to the bold-lead paragraph it now resembles) the consumer's own and not this extension's. The knob that would close it here, unbuilt and not decided: space before the title paragraph, which means a named style in `template.dotx` rather than a change to the filter. It stays closed until a second consumer meets the same shape, the request having accepted the flat result as it stands.

The template probe read in Word 16.0.20527 on 2026-10-29 gave: no border, icon or table, the body justified and hyphenated like the prose around it, the heading titles out of the table of contents, and a bold title with body spacing reading as a run-in subheading, the bodyless one above the next callout's body as if it were that body's title.

## Five shapes are one case, measured rather than assumed

Measured on 2026-10-29 against quarto 1.10.19, on throwaway renders carrying `::: {.callout-warning}`, `::: callout-note`, a `title="..."` attribute, a bodyless callout and `icon=false collapse=true`:

- the `Callout` handler of a user filter fires at `post-ast` and at `pre-quarto`, once per callout, over every one of those shapes, and returning a `Blocks` list in its place produces a DOCX with zero `w:tbl` and no `word/media` at all, the type icon PNG included;
- the title paragraph comes out `FirstParagraph` after a heading and `BodyText` otherwise, with `w:b` and `w:bCs` on its run, which is the form the user measured inside the table on `docs/snds/2026-10-04_prise_snds-plan.docx` and the form `template.dotx` hyphenates, `First Paragraph` being based on `Body Text`;
- `appearance`, `icon` and `collapse` change nothing, Quarto's `Callout` constructor consuming all three before any renderer sees the node, so the flatten reads none of them;
- the body's own blocks pass through untouched, a bullet list, bold inlines and an inline link included;
- nested callouts flatten too, and Quarto's hard `fail("Found a nested callout in the document")` is never reached.

The flatten happening at `pre-quarto` is also what settles the interplay with `docx-list-style.lua`: that filter runs at `post-quarto` and meets the list at body level, like any other list, so a tight item keeps `Compact` and a loose one takes `List Item` as it would anywhere.

## A cross-referenced callout is exempted because the reference degrades visibly

Flattening at `pre-quarto` means Quarto's `crossref_callouts` never sees the callout, so it gets no number and no bookmark.
Measured the same day on a probe carrying `::: {#nte-x .callout-note}` and a `@nte-x` reference: the render exits 0 under a `WARNING: Unable to resolve crossref @nte-x` and the Word text reads `?@nte-x`.
Carrying the identifier onto a surviving Div would restore the bookmark and nothing else, the reference text coming from machinery that no longer runs.
So the choice was between that string in a consumer's document and one guard, and the guard won: it costs one branch and one test case, and it fires on nothing today, none of the thirteen callouts carrying an identifier and nothing referencing one (`rg` over `eds-prise/docs/`, 2026-10-29).

**What the exempted path actually delivers, measured by the adversarial walkthrough of 2026-10-29 on quarto 1.10.19**, and new to this record: the number, and not the link.
On a probe carrying `::: {#nte-x .callout-note}` with a `@nte-x` reference and the guard in place, the reference text reads "Note 1" and `w:hyperlink w:anchor="nte-x"` is written, while the document carries `bookmarks: ['section']` and no `w:bookmarkStart` for the callout at all, so the internal link dangles in Word.
The decision stands on that measurement rather than against it: "Note 1" with a dead link is still better for a reader than the `?@nte-x` of the flattened path, and the dangling anchor is Quarto's own behaviour on a path this filter leaves untouched.
The second fact is about the guard's width: `::: {#my-aside .callout-note}`, an identifier with no crossref prefix, is exempted by `callout.attr.identifier ~= ""` and keeps the bordered table and the icon while getting **no number at all**, its cell holding the body text alone, so for that shape the exemption pays the table for a capability the callout cannot have.
Narrowing the guard to an identifier that resolves to a crossref category was weighed and not built: across every `.qmd` of `~/Documents` and `~/admin`, 97 callout divs, **zero carry an identifier of any kind**, so nothing consumes it.
The shape to watch, which would reopen it, is an identifier put on a callout for HTML's sake in a document that also renders DOCX.

## Why the three other places were rejected, and why doing nothing does not hold

- **`pre-ast`, on the author's own `Div`.** The only route that can keep the title in the outline, and disqualified by exactly that: the page break and the section number measured above are the opposite of what the request asks for. It would also have to reimplement Quarto's title resolution over the heading form, the `title=` attribute and the untitled case, and it adopts a stage no filter of this repository uses.
- **`post-quarto`, on the rendered `docx-callout` Div.** Disqualified by coupling: it would match the two raw-markup string literals of Quarto's bundle, and it inherits the raw `w:pPr` spacing overrides that `openXmlPara` and `removeParagraphPadding` write into the title and body paragraphs, so leaving the weight as it stands would need a second pass to undo them.
- **A project filter in `eds-prise`.** Disqualified by the argument that already rejected a `prek` hook for the `collab-comments` store on 2026-10-26: the filter serves every consumer of the theme while living in one of them.
- **Doing nothing, on the hypothesis that a Quarto option already covers it.** Disqualified by reading `calloutDocx`: both of its branches emit a `w:tbl`, and `callout-appearance: minimal` is folded into `simple` with the icon off by the `Callout` constructor, so it drops the icon and keeps the table. The format already sets `callout-appearance: simple`.

## What the tests cover, and what the walkthrough of 2026-10-29 added

**The stub is not the function.** `support.lua`'s `as_inlines` covers the four types the handler meets and stops there, where the real `_utils.lua` of Quarto's datadir carries a `List`/`table` branch and mutates its input destructively. A case that hands the stub a table of Blocks therefore falls through to `pandoc.Inlines(obj or {})` and passes where the real function would call `blocks_to_inlines`. So a unit case can only ever prove what the handler does with a node of the measured shape, never that Quarto still hands it one, which is what the render probe is for.

**What the flatten drops and nothing records elsewhere: the callout's own `Attr`.** The handler returns `blocks` and never carries `callout.attr` onto anything, where `docx-layout-flatten.lua` deliberately keeps the Div so a class the author put beside the layout keeps working. A `.column-margin`, a `dir=` or a `lang=` on a callout therefore disappears with no trace. Not built, on a measurement of 2026-10-29: of the 21 callout divs in `~/Documents` and `~/admin` that carry anything beyond their `.callout-*` class, every single extra key is one of `appearance`, `collapse` and `icon`, which the `Callout` constructor consumes before the node exists, so none of them is in the `Attr` the handler discards. The asymmetry with the layout filter is deliberate until a real one appears.

Since 2026-11-14 `example.qmd` also renders to DOCX through `pages.yml`, and the filter runs on its seven callouts unasserted: the probe stays the coverage.

## Open points

- **The weakest assumption**: that Quarto keeps its `Callout` node reachable from a user filter entry point. It holds as long as that stays true; if it fails, the flatten stops silently and the table comes back, which is the failure mode a Quarto upgrade would produce and which the DOCX probe's conditions are there to catch.
