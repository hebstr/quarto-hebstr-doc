# Les tables DOCX s'écrasent parce que Quarto les imbrique, et le thème les désimbrique

Note de décision, 2026-09-15. Elle renverse celle du 2026-09-11, qui situait le défaut dans `gt` et le correctif dans le paquet R `hebstr`.
Mesuré sur la sonde : les tables Markdown et `kable` sortent au niveau du corps `tblW auto` sans `w:jc`, donc à gauche sous Word, le `gt` gardant son `jc center`.

**Décision : `filters/docx-caption.lua` sort de sa table enveloppe tout float DOCX dont le contenu est une table, et la pose au premier niveau du document, légende puis table, l'identifiant du float porté par une `Div` pour que Pandoc écrive le signet des renvois.**
**Étendue aux figures le 2026-10-25** par la section « Every float wrapper of one cell goes, figures included ».

## Le diagnostic du 2026-09-11 est réfuté par une table du même document

Mesuré le 2026-09-15 sur `md-nesrine/docs/2026-09-06_rapport-stat.docx` (v4.3.0, contrôlé sous Word par l'utilisateur sur trois captures) et sur `md-nesrine/docs/2026-09-06_tables.docx` :

```
| Table                         | tblPr de la table interne                  | Dans l'enveloppe | Word    |
|-------------------------------|--------------------------------------------|------------------|---------|
| tbl-baseline, rapport         | flextable : autofit, pct 5000, sans grille | oui              | écrasée |
| tbl-baseline, tables.docx     | identique                                  | non              | correcte|
| Annexe 1 (VIF), rapport       | gt : auto 0, sans grille, marges 60        | oui              | écrasée |
| date-point, rapport           | identique à l'annexe                       | non              | correcte|
```

Deux tables aux `w:tblPr` identiques rendent correctement ou s'écrasent selon la seule imbrication.
La note du 2026-09-11 comparait les `w:tblPr` des familles sans voir que les onze `flextable` et les quatre `gt` du rapport étaient tous imbriqués ; « le défaut est dans `gt`, et il est total » ne tient pas, `date-point` étant un `gt::gt()` nu que Word met en page correctement.
Les `flextable` du rapport n'étaient pas corrects non plus : l'utilisateur a relevé le 2026-09-15 des colonnes non adaptées au contenu, là où `tables.docx` l'est.

L'enveloppe est la table à une cellule que Quarto construit pour tout float référencé, annexe ou non.
Pandoc l'écrit `w:tblLayout fixed`, `w:tblW pct 5000` et une grille d'un `gridCol` de 7920 twips, largeur nominale de Pandoc et non la largeur utile de la page (9066 twips pour l'A4 aux marges de 1417).
Le `fixed` vient de la largeur relative que Quarto donne à sa colonne : mesuré sur Pandoc 3.11, une table à largeur de colonne relative sort `fixed` et `pct`, une table à largeur par défaut sort `auto` sans `w:tblLayout`.

`filters/crossref-anx.lua` n'y est pour rien : `tbl-baseline` n'est pas une annexe.

## La branche `flextable` de `tbl_qmd()` n'a jamais tourné dans le rapport

`.is_docx()` (`R-hebstr/R/opts.R`) ne lit que l'option `hebstr.docx`, que seul `export_tables()` pose, jamais pendant l'évaluation d'un chunk.
L'Annexe 1 de la v4.2.11 était donc déjà un `gt` (marges de cellule à 60, `tblW auto`), et le « correctif sans effet » rapporté le 2026-09-15 ne l'a pas exercé.
L'aurait-il été, un `flextable` imbriqué s'écrase aussi.
La branche reste en place dans `hebstr` ; elle ne porte plus de justification de largeur.

## Pourquoi désimbriquer

C'est la seule voie dont le résultat est déjà observé dans Word : une table de premier niveau, `gt` comme `flextable`, y rend correctement sur ce document même.
Elle corrige d'un coup les tables référencées et les annexes, sans toucher au R ni aux projets consommateurs, et `gt::gt()` redevient acceptable dans un chunk d'annexe.
Le couplage à la forme de l'enveloppe Quarto n'est pas neuf, `docx-caption.lua` le porte déjà pour styler les légendes.
`Table Caption` porte `keepNext`, donc la légende reste avec sa table sans l'enveloppe.
`filters/docx-cell-paragraph.lua` ne sert plus pour ces tables, puisque aucune ne finit une cellule ; il reste une garde pour toute table brute qu'un autre mécanisme placerait en fin de cellule.

## Voies écartées

**Garder l'enveloppe et lui retirer sa largeur relative**, pour que Pandoc l'écrive `auto` sans `fixed`.
Une ligne de filtre, mais aucun témoin : une table interne à 100 % dans une cellule de largeur automatique est une définition circulaire, et rien ici ne dit comment Word la résout.

**Écrire des largeurs de colonnes explicites côté R** (`w:tblGrid` et `w:tcW` sur les `flextable`, annexes et `date-point` passées en `flextable` fixe).
Une largeur fixe survit à l'imbrication, mais elle n'est plus adaptée au contenu par Word, elle touche quinze tables et deux dépôts, et la branche `.is_docx()` ne se déclenche pas dans un chunk, ce qui exige un autre déclencheur.

**Réécrire le `w:tblPr` des tables `gt` vers celui de `flextable`**, filtre retenu puis écarté le 2026-09-11.
Il copiait les propriétés d'une famille qui s'écrase elle aussi dans l'enveloppe.

**La branche `flextable` de `tbl_qmd()`**, décision du 2026-09-11.
Elle traitait un symptôme mal attribué et ne s'exécute pas dans le rapport.

## Ce qui reste ouvert

- Le sort de la branche `.is_docx()` de `tbl_qmd()` et de l'alias `gt_qmd()` dans `hebstr`.
- Le calcul mort de `gt:::create_table_props_component_xml()`, qui mérite toujours une issue amont, sans rien régler pour les versions installées.

## Every float wrapper of one cell goes, figures included

Decision note, 2026-10-25, taken with the user in `/design` and implemented the same day.
It qualifies the 2026-09-15 decision above rather than replacing it: the route is the same, its condition `is_tabular` is what goes.

**Decision 1: `filters/docx-caption.lua` returns the cell's blocks for any float wrapper of one cell, whatever that cell holds, so a figure leaves it exactly as a table already does.**

**Decision 2: the same filter styles the caption of a panel float, which sits at body level and which its `Table` handler never reaches.**

A layout row of two cells or more, left open here, is closed by the section "A layout row of several cells stops being a table in DOCX".

### Quarto sizes a panel against a page width of its own, and the cell it lands in is cut from the real one

Measured 2026-10-25 on a probe carrying the authoring form of `eds-prise/docs/csi/csi.qmd`'s `fig-voies`, an R chunk with `fig-subcap` and `layout-nrow: 2` over two PNG of its `output/`:

```
| quantity                     | value              | where it comes from                              |
|------------------------------|--------------------|--------------------------------------------------|
| text column of template.dotx | 9066 tw (6.296 in) | pgSz 11900 − 2 × 1417                            |
| wrapper grid                 | 7761 tw            | Pandoc, 98 % of a fixed 7920 tw nominal          |
| panel image, one column      | 9060 tw (6.292 in) | Quarto, 96.8 % of `page-width`, which defaults to 6.5 |
| panel image, two columns     | 4680 tw, cell 3880 | Quarto, 50 % of 6.5 in                           |
```

Pandoc's 7920 is not read from the reference document: the same probe rendered `--to docx`, on Pandoc's own `reference.docx` and its different geometry, writes the same 7761.
Quarto's half is `wpPageWidth()` in Quarto's `share/filters/main.lua`, which returns `page-width` or 6.5, so the image is sized against a page this document does not have.
That mismatch is Quarto's, and it bites on a narrow text column: clipping needs the image to pass `0.98 × T − 216`, which puts the threshold near 9465 tw (6.57 in) and catches A4 at 2.5 cm margins, `template.dotx` among them.
The extension-free render escapes it for its geometry rather than for its wiring, its image left at 8400 tw under a wider default column: the panel comes out whole there (LibreOffice, 2026-10-25), the shape being the same.

**The shape reported from eds-prise on 2026-10-24 was read one level too high.** There is no wrapper declaring two `w:gridCol` of 7761: each panel gets its own one-column table of 7761, holding its own subfloat wrapper, also 7761, and the 15522 total is what counting `gridCol` across nesting returns. The row does not run off the page, and an image allowed to overflow ends at 9060, inside the text column by 6 tw.

**What a renderer cuts the image at is the `w:tblW` percentage, not the grid**, which is why the overflow against the nominal grid, 1299 tw, is not what is lost. The wrapper carries `w:tblW pct 4900`, 98 % of the real text column, so its cell holds 8885 tw less the 216 tw of cell margins, and the 9060 tw image is clipped some 390 tw (0.27 in) short. Measured on the captures of 2026-10-25 by the rightmost ink of the panel, against the left edge of the text column: 8611 tw under Word and 8589 tw under LibreOffice, both cutting the panel's label mid-word, against 8819 and 8918 tw in the lifted build, where the label ends on its own. The same rule covers the single float that is not clipped at all, its `pct 5000` cell holding 8850 tw of content under a 7992 tw image.

### Word clips too, and at the same place as LibreOffice

Measured against Word 16.0.20430 through `word-render --capture` on 2026-10-25, on the probe above: Word cuts the panel vertically, the panel's label coming back as « Codes recherc », where the same page of the lifted build carries the label whole.
LibreOffice does not follow the grid, the two renderers stopping 22 tw apart on the same cell, and Word does not let the image overflow.
The capture also answered what was the weakest assumption of the decision, Word laying a body-level image out at least as well as a wrapped one: pagination, both subcaptions and the two cross-reference hyperlinks are unchanged between the two builds.

### What the lift buys that no width fix does

It keeps the 6.292 in the author asked for, where every other route pays width for containment.
It is the route already measured, decided and validated under Word for tables, on 2026-09-15 and 2026-09-16, so it extends a rule instead of opening a second one, and it leaves the filter one uniform statement: a float wrapper of one cell is never kept.
Centring survives it, `Figure` carrying `w:jc center` in `template.dotx` and `Captioned Figure` being `basedOn` it (checked 2026-10-25 on a float narrowed to 30 %, whose paragraph properties come out identical with and without the lift).
Bookmarks survive it too, the four of the probe resolving in both builds.

### What the implementation of 2026-10-25 settled

A layout row is recognised by the `quarto-layout-cell` class prefix on a Div in its only cell, which is also what keeps a one-cell table an author wrote from being taken for a wrapper, `single_cell` already excluding anything with a header row.
The body-level caption is a second filter pass rather than a `Blocks` handler beside the `Table` one: a single traversal would restyle a wrapper's caption before the `Table` handler sees it, and the lift would then never fire.

### Routes rejected, each on its own measurement of 2026-10-25

**`ColWidthDefault` on the wrapper's colspecs**, which makes Pandoc write `tblW auto` and drop `tblLayout fixed`.
Rendered worse than the baseline under LibreOffice, the panel clipped earlier still.

**Colspecs multiplied by 9066 / 7920**, so Pandoc's nominal lands on the real text column.
The grid comes out at 9066 exactly, but `w:tblW` goes to `pct 5723`, above 100 %, and the panel is still clipped by the 216 tw of cell margins. Would also hardcode the template's geometry in Lua.

**`page-width` in the `docx:` block.** One line and no code, and it is the only lever that covers a multi-column layout, but it buys containment with width: at 5.5 the panel is still over its cell, and fitting one takes about 5.1, which is 19 % under the text column for every layout div of every consumer. It fixes neither the double nesting nor the overflow of a plain float. Kept as the fallback if the lift ever fails under Word.

**Composing the two panels into one image on the R side**, in eds-prise.
It reopens the manual tuning of the Euler outer labels, drops the `(a)` / `(b)` subfloats and the cross-reference to one of them, stays per-document where the defect is stack-wide, and lands at about 5.55 in, narrower than a lifted panel.

### What the walkthrough of 2026-10-25 kept and what it left

One fix out of eight findings (`/audit:walkthrough _extensions/hebstr-doc/filters/docx-caption.lua --reviewer posit-dev:critical-code-reviewer`, cross-model L1 on five and L2 on two).
A layout row of several cells now loses its column alignment (reduced the same day to the sub-float and chunk forms, the section "A layout row of several cells stops being a table in DOCX" flattening an author's fenced row before any table is built), `unalign` rewriting every colspec to `AlignDefault`, because Pandoc writes that alignment as a direct `w:jc` on every paragraph of the cells and a direct alignment outranks a style in Word: on `tests/docx-cell-probe.qmd` the sub-caption left inside the row carried `jc=left` under a `TableCaption` the template resolves to `center`, while its lifted sibling at body level carried none, so one float's two sub-captions read differently aligned.
`layout_row` subsumes the earlier `single_cell(tbl) and holds_layout_cell(...)` test, and a table holding no `quarto-layout-cell` Div keeps the alignment its author gave it, which is what keeps a Markdown table out of the reset.

The seven left as noted, each on a measurement, so that a later review reads them as decided rather than missed:

- A Markdown hard break in a caption stays a `w:br` in the caption paragraph, `split_caption` keying on the raw `<br>` that `hebstr::str_fig()` writes.
  Promoting every `LineBreak` would move the second line of an author's two-line caption into `*CaptionSubtitle`.
  Nine captions carry a break across `~/Documents` and `~/admin`, all of them the raw form, none a hard break.
  What is over-broad is the `caption carries a line break` assertion of `tests/docx-template-assert.py`, which would fail on such a caption; it stays as the guard.
- `restyle` returns at the first caption of a block list, so a second caption in the same list would keep its raw `<w:pPr>`.
  No Quarto shape produces it, each float keeping its caption inside its own Div: two panel floats in one document were rendered to check the one shape whose caption sits outside a wrapper, and both overall captions came out styled, with no paragraph carrying two `w:pPr`.
- `top = i < #blocks` reads "not the last block" as "caption above its content", so a block following a bottom caption would flip it to `Table Caption`.
  Quarto writes the caption first or last in every shape rendered here.
- `single_cell` ignores `col_span` and `row_span`, so a one-cell row spanning several columns would be lifted and lose its grid.
  Zero `w:gridSpan` and zero `w:vMerge` in either rendered DOCX probe.
- A caption whose title trims to empty leaves its subtitle orphaned, Pandoc dropping a `Para` that carries no inline.
  `str_fig()` takes its title as a required argument and none of its fourteen call sites passes `""`.
- A table caption moved to the bottom takes `Image Caption` and loses the centring the HTML theme keeps through its type-keyed `.quarto-float-tbl` rule.
  Position is the rule for DOCX, and parity with HTML is not assumed.
- `is_caption` matches a substring of the first raw `openxml` inline, so a hand-written raw paragraph naming `ImageCaption` would be restyled into the same style family.

## A layout row of several cells stops being a table in DOCX

Decision note, 2026-10-25, taken with the user in `/design`.
It closes the point the section "Every float wrapper of one cell goes, figures included" left open, and it drops the premise that point rested on.
The three `::: {layout-ncol=2}` rows of `eds-prise/docs/annot/annot-doc.qmd` each hold a labelled `fig-cap` chunk beside their prose, and that document renders `hebstr-doc-docx`.
Read under Word 16.0.20430 on 2026-10-25 by the user, through `word-render --capture` on `ju-TP2`, captures 018 to 020: Quarto gives each cell 4533 tw (8.00 cm) of a 9066 tw column, and `body-contexte-hover.png` lands there at 12.96 cm, `body-progress.png` at 9.73, `sidebar-saisie-1.png` and `-2.png` at 9.01 each, all four cut at the cell edge.
No `a:srcRect` anywhere and every width-to-height ratio exact, so it is overflow and not a crop; the same report's figures outside a row are capped at the text column and come out whole.

**Decision 1: a `pre-quarto` filter on the `docx:` block removes the five layout keys (`layout`, `layout-ncol`, `layout-nrow`, `layout-align`, `layout-valign`) from an author's Div, so Quarto builds no layout table at all and the cells' blocks land in the body in order.**
Each float keeps its own one-cell wrapper, which `docx-caption.lua` lifts already, so an image comes out at the size Pandoc gives it in the body, capped at the real text column.
The three defects of the multi-cell path go together: there is no cell left to clip against, no `tblCellMar` inset and no column alignment to write.
The scope stops at a Div, and deliberately since 2026-10-25: a layout container Quarto promoted to a float carries its keys on the `FloatRefTarget` instead and keeps its table, the limit « What stays open » below names, and the filter registers no float handler, which `test_no_float_handler_so_a_promoted_row_keeps_its_table` pins so that adding one fails loudly rather than reshaping `tests/docx-cell.sh`'s probe in silence.
That case reads the filter's one pass, `support.load_filter` defaulting to it, so a float handler added in a second pass would escape it.

**Decision 2: `template.dotx` keeps the 108 tw `tblCellMar` of its `Table` style.**
With no layout row left as a table, that inset only reaches a table the author wrote, where it is padding rather than a misalignment.

**Decision 3: `layout_row` and `unalign` stay in `docx-caption.lua`.**
They are what covers a layout row Quarto promoted to a float, whose cells carry `quarto-layout-cell-subref` and whose keys travel on the `FloatRefTarget` rather than on a Div, which is why Decision 1 does not reach it.

### What the probe of 2026-10-25 measured

A throwaway project rendering `::: {layout-ncol=2}` over one 5 in and one 2 in PNG at 120 dpi, once bare and once as labelled figures, to `hebstr-doc-docx` and as a control to `docx`, under Quarto 1.10.19 and Pandoc 3.10.

- **`unalign` never reaches an author's layout row.** At `post-render` each of its cells holds a classless Div, where `holds_layout_cell` matches `quarto-layout-cell-subref` alone, which Quarto writes for the chunk form. The alignment fix of 2026-10-25 therefore covers `tests/docx-cell-probe.qmd` and nothing in a consumer, and no remedy resting on that predicate could have covered this shape either.
- **A float in a layout row keeps its intrinsic size**, 7261 tw in a 4317 tw cell on the probe, which is the consumer's shape and the large clip.
- **A plain image in a layout row is sized by Quarto to `page-width / ncols`**, 4680 tw by default, which still overflows the 4317 tw a cell leaves, and an image smaller than that share is enlarged to it. Quarto overwrites an author's own `width=` there.
- **A percentage image width resolves against the real text column** of the reference document, 50 % giving 4530 tw of 9066, so a width a filter sets needs no geometry constant.
- **Quarto already breaks a row of two floats**: cell 2 comes out blank and the second float lands in a table of its own at `tblW pct 2500`. Present in the extension-free control, so upstream.
- **The 108 tw inset comes from the `Table` style** of `template.dotx`, inherited from Pandoc's `reference.docx` and named nowhere in `tools/build_template.py`; no cell carries a `tcMar`. A `gt` table is unaffected, its raw XML carrying its own 60 tw margins.
- **Blast radius**: four layout uses across every document declaring `hebstr-doc-docx`, the three rows of `annot-doc.qmd` and the `layout-nrow: 2` of `eds-prise/docs/csi/csi.qmd`, which the lift already serves. md-nesrine declares the format and uses no layout.

The trial of Decision 1 on that probe leaves no table in the body, the images at 7261 and 2904 tw, no `w:jc`, captions styled `CaptionedFigure` and `ImageCaption`, and both cross-references resolved.

### Why flattening rather than fitting the content to the cell

It extends the rule this filter family already carries, that an enveloping table is never kept, instead of opening a second geometry mechanism beside it.
It needs no constant and no heuristic: the attribute is the author's own, where a `post-render` remedy would have to recognise a table Quarto no longer labels.
And it keeps the size the author asked for, where fitting the cell puts a UI screenshot at 8.00 cm, under what its text needs.
What it trades is the juxtaposition itself: a Word reader reads the two cells one under the other, where HTML keeps them side by side.

The weakest assumption is that Quarto reads the layout option from the Div attribute alone at that stage, and a second probe of the same day, over the five authoring shapes rather than two, draws the line elsewhere than the authoring form: the option sits on a Div for a fenced row with no id, for an unlabelled chunk and for a labelled chunk with no subcaption, and inside a `FloatRefTarget` custom node wherever Quarto promoted the layout container to a float, which a fenced row carrying a float id and a labelled chunk whose subcaptions make it a parent float both are.
Word 16.0.20430 read the result on 2026-10-25, `word-render --capture` on `ju-TP2` over `tests/docx-template-probe.qmd`: the row's two figures come out one under the other on pages 4 and 5, neither clipped, each caption starting at the body margin like the prose above it, and the eight cross-references resolve as hyperlinks.
The document still paginates at 5 pages, the two figures the probe gained included.

### Routes rejected, each on its own measurement of 2026-10-25

**Fitting the content to the cell** (widen the predicate, clear the alignment, set each image to its column share as a percentage).
The exact share is only computable once the cell margins are zero, so it drags the template with it; it needs a heuristic on an unlabelled table, with a false positive available on an author's table with explicit column widths; and it lands the consumer's screenshots at 8.00 cm.

**`tblCellMar` to zero on the `Table` style, alone.**
Closes the inset and leaves the clipping and the alignment open, while taking the padding off every Markdown table of every consumer.

**`page-width` in the `docx:` block.**
Disqualified by measurement: a float in a layout row ignores it, so it moves none of the consumer's four clipped images.

**A per-chunk `out-width` in the consumer document.**
Pandoc resolves a percentage against the text column rather than against the cell, so the value that fits under Word shrinks the image by as much in HTML, where the column already constrains it.

### What the implementation of the same day settled

`filters/docx-layout-flatten.lua` is wired `pre-quarto` under `docx:` alone, after `crossref-anx.lua`, and it keeps the Div while dropping the five keys, so a class the author put beside the layout keeps working.
It carries the format guard its siblings carry although the wiring already scopes it, on the precedent of `docx-list-style.lua`.

### What stays open

- A layout row Quarto promoted to a float keeps all three defects, which is a fenced row carrying a float id and a labelled chunk whose subcaptions make it a parent float; an unlabelled chunk and a labelled chunk with no subcaption are reached like a bare fenced row. No document declaring `hebstr-doc-docx` writes either shape, `csi.qmd`'s `layout-nrow` being served by the lift, and Decision 3 keeps the alignment reset for its `gt` sub-float cousin. The float-id fenced row is written three times in one other consumer project (measured 2026-10-25), which declares `hebstr-book-html` alone and so carries neither this filter nor a DOCX output; that project becomes a consumer of this gap only if the theme sharing of [PLAN.md](../plan/PLAN.md) lands and it gains a DOCX format.
- The empty paragraph Quarto leaves between two floats of one row, the upstream break measured above, survives the flattening. It carries a space and no height of its own, and the Word pass of 2026-10-25 shows nothing where it sits.
- Whether `example.qmd` should carry a layout row once it renders DOCX, which is the deferred step 3 of the DOCX validation item in [PLAN.md](../plan/PLAN.md).

### What the walkthrough of 2026-10-25 on this filter kept and what it left

Nine findings (`/audit:walkthrough _extensions/hebstr-doc/filters/docx-layout-flatten.lua tests/test_docx_layout_flatten.lua --reviewer posit-dev:critical-code-reviewer --auto`, cross-model L1 on six and L2 on three), four accepted, two rejected, three noted.
What it corrected is the stated reach, in the filter's header and in the two notes that repeated it, and what settles it is a `pre-quarto` probe over the five authoring shapes rather than the two of the earlier probe.
Two cases joined the suite: `test_a_chunk_row_loses_its_key_like_a_fenced_one` for the reach the header denied, and `test_no_float_handler_so_a_promoted_row_keeps_its_table` for the limit Decision 1 now states.
The float handler the gap would call for was declined by the user the same day, documenting the limit over a behaviour change that would have reshaped `tests/docx-cell.sh`'s probe; the three defects therefore stay open on the two promoted shapes, under « What stays open » above.

The three left as noted, each on a measurement:

- `layout-align` and `layout-valign` are dropped even where Quarto's `attr_has_layout_attributes` builds no table, that predicate keying on `layout`, `layout-ncol` and `layout-nrow` alone. Both keys are read only on an Image, on a layout cell and in the LaTeX path, none of which a bare Div reaches in DOCX, and neither appears in any `.qmd` of `~/Documents` or `~/admin` outside this repository (measured 2026-10-25), so narrowing the strip would add a branch to preserve an inert attribute.
- `support.load_filter` defaults to the first pass, the caveat Decision 1 now carries.
- Flattening removes a presentational table, which Word's screen-reader navigation announces as a table, so the two promoted shapes carry an accessibility cost beside the geometric one.

The two rejected, so that a later review reads them as decided rather than missed:

- **The `.cell` strip is not output-neutral by arithmetic alone.** The finding's two examples, the `layout-nrow: 2` chunk of `tests/docx-template-probe.qmd` and that of `csi.qmd`, both carry `fig-subcap` and are therefore float-promoted, which this filter never reaches; the residual, that a flattened row loses its juxtaposition, is the trade-off the header states.
- **`KEYS` is the house convention rather than a weak name.** Its siblings carry `STYLE`, `TYPE`, `LANG`, `PAGE_BREAK`, `CLOSING_PARAGRAPH` and `CAPTION_MARKER`, and this file deals in no other family of keys.

## Références

- `gt:::create_table_props_component_xml()`, lu sur la 1.3.0 installée dans `~/Documents/services/md-nesrine/rv/library/`
- [TableWidth Class, qui reproduit le texte ISO/IEC 29500 de `w:tblW`](https://learn.microsoft.com/en-us/dotnet/api/documentformat.openxml.wordprocessing.tablewidth)
- [DESIGN-DOCX-TEMPLATE.md](DESIGN-DOCX-TEMPLATE.md), pour le filtre de légendes et le gabarit
