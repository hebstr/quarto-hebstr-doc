# PLAN-FEAT.md: hebstr-doc feature additions

Born of the sourced reco of 2026-07-20 (official Quarto docs plus community practice).
The structural backlog and the release live in [PLAN.md](PLAN.md); this file covers feature additions only.

## Objective

Close the gaps between `hebstr-doc` and the HTML surfaces Quarto exposes natively, prioritising the points where the official docs date or contradict work already engaged.

## Success criteria

- Theme contrast is measured, not assumed.
- Each addition is illustrated in `example.qmd` and renders without error through `quarto render example.qmd --to hebstr-doc-html`.
- No new default is imposed on consumers without an explicit decision (illustrating in `example.qmd` is not wiring into `_extension.yml`).

## Out of scope

- Migration to `_brand.yml` or the `brand` extension type: a public API break, already rejected in [PLAN.md](PLAN.md), to revisit only if the SCSS API becomes a burden.
- DOCX validation stays in [PLAN.md](PLAN.md). Typst has been dropped since 2026-09-29.
- Any third-party extension duplicating a native: modification date (`date: last-modified` is in place), lightbox, icons, diagrams.
- Glossary and tooltips: a fragmented community space with no consensus to adopt, to build only if a real consumer need appears.

## Steps

### 1. Accessibility measurement through `axe`

Makes the « Accessibility audit » item of [PLAN.md](PLAN.md) mechanical.

Three obstacles found on 2026-07-20, to settle before retrying:

- **`-M axe:true` does not work.** The option reaches pandoc as metadata (`pandoc -M axe:true`) and never the Quarto format config; the key must live under the format.
- **The `debug` profile the docs recommend assumes a project.** There is no `_quarto.yml` here, `example.qmd` being a standalone document: either edit its front matter temporarily, create a project, or give up the profile.
- **`axe` renders its verdict in the browser**, not in the static HTML; the docs say the check goes through manual inspection in preview.
  Headless chromium (`/snap/bin/chromium`) is workable: `--dump-dom` executes injected JS, which allows clicking, reading the resulting DOM and reporting a verdict, snap confinement only requiring the file under `$HOME`.
  The `output: document` mode of axe under `--dump-dom` is still to test; neither playwright nor puppeteer is installed.

Blocker: the choice of how to read the `axe` results (headless against a direct contrast calculation).

Steps, once the reading mode is chosen:

- [ ] Choose between `axe` driven headless and a direct computation of WCAG contrast ratios from the SCSS values (deterministic, offline, but covers contrast only, not structure or labels).
- [ ] Collect the violations on `example.qmd`.
- [ ] Target the callouts' `color-mix` model first. Code-chrome contrast is closed ([PLAN.md](PLAN.md) « Accessibility audit »).
- [ ] Fix, then report the result in [PLAN.md](PLAN.md).

Introduced in Quarto 1.8; `quarto-required` is already `>=1.10.19`, no raise needed.
Doc: https://quarto.org/docs/output-formats/html-accessibility.html

### 2. `respect-user-color-scheme`

- [ ] Add `respect-user-color-scheme: true` to the `html:` block of `_extension.yml`.
- [ ] Check that `filters/toggle-position.html` does not reintroduce a theme flash on load.

### 3. Illustrations without wiring

Show the theme holds on these surfaces without imposing a default on consumers.

- [ ] `code-annotations: hover`: test compatibility with `code-window` before illustrating (Quarto already documents `code-link` as incompatible with `code-line-numbers` and `code-annotations` under knitr).
- [ ] An `.appendix` section and the choice of an `appendix-style`; the container has been styled since v1.2.0 (`theme-base.scss`, `#quarto-appendix.default`), but no section or `appendix-style` key exercises it.
- [ ] A `layout-ncol=2` block.
- [ ] A `.column-screen` block (full width; to weigh against `body-width: 950px`).
- [x] Done 2026-09-23 (`c5c5f93`): a « Margin note » section (`.column-margin`), the `penguins-mass-histogram` figure (no label, with a caption) and the `penguins-mass-summary` chunk of the « Code block » section with `collapse: false`, the only form that yields a `.cell-output` under the format's defaults.

Doc: https://quarto.org/docs/authoring/code-annotation.html and https://quarto.org/docs/authoring/appendices.html

### 4. Reachability of the layout chrome (settled 2026-11-07)

The eight variables `$navbar-*`, `$sidebar-*`, `$footer-*` shipped in v1.0.0 take effect only inside a project layout, and the extension ships no project type: they are near-unreachable public API.

- [x] **Settled 2026-11-07 in `/design`, on the second option, demonstrated rather than documented** ([DESIGN-DOCS-SITE.md](../design/DESIGN-DOCS-SITE.md)): the documentation site under `docs/` is an ordinary website project consuming `hebstr-doc-html`, exactly what a consumer would mount, so no project type is contributed and the eight variables gain their first consumer with no new mechanism. The dependency on route A of the extraction, declared here on 2026-09-27, is cut at the same time.

### 5. `anx` crossref type: numbered annexes (shipped 2026-08-29 in v1.4.0)

Decided 2026-08-29 with the user, from the real need of `~/Documents/services/md-nesrine`: three annexes that must be numbered, captioned and citable like a table without being tables.
Only a `crossref: custom: [{kind: float, key: anx, ...}]` produces that outside a book project; Quarto has no annex prefix, and `crossref: appendix-title`/`appendix-delim` only letter a book's chapters.
Unrelated to the `.appendix` section of step 3, an end-of-document HTML section rather than a numberable float.
The mechanism and its consumer-side traps live in `CLAUDE.md` at `b28c41a` (§ « Custom crossref type : `anx` ») and in the memory `project_quarto_custom_crossref_float`.

What still binds:

- **Wired in `_extension.yml` against this file's success criterion, on purpose**: a crossref type exists only if declared, and a consumer cannot enable it without duplicating the declaration in every document. The cost for a consumer who never uses it is nil, no existing float carrying a `tbl-anx-`/`fig-anx-` id.
- **Two routes rejected, do not reopen.**
  - An R helper (`anx_qmd()` in the `hebstr` package) emitting the div through `knitr::asis_output()`: implemented then abandoned, it forces `gt::as_raw_html()` and so three silent traps (`inline_css = TRUE` routes through juicyjuice and V8 and kills the render far from the cause; a literal `id` is reread by Quarto as a sub-float once the table is a direct child of the float; bare HTML wraps gt's `<style>` in a `<p>`). The filter removes that plumbing and works for any engine, jupyter included.
  - A `knitr::opts_hooks$set(label = )` hook rewriting `anx-x` to `tbl-anx-x`: it works (verified) but hijacks the `label` option of every chunk, makes the feature R-only and inverts the degradation mode: without the hook an annex loses number and caption with only a warning, while `tbl-anx-x` without the filter degrades to an ordinary captioned `tbl` float. The composite prefix also carries what decides `tbl-cap` against `fig-cap`.
- **Digits, not letters.** Lettering A/B/C was asked for then dropped on 2026-08-29: there is no `anx-labels` (the `crossref` schema is `closed: true`), so it would take a global `labels: "alpha A"` and then six re-pins (`fig-labels`, `tbl-labels`, `eq-labels`, `sec-labels`, `lst-labels` back to `arabic`, `subref-labels` to `alpha a`) imposed on every document for a cosmetic effect on one type.
- `parent_id` is not yet set at `pre-quarto` (`crossref_mark_subfloats` runs after the entry point), so no nesting guard is writable in the filter; the non-passing case the test covers is the prefix not anchored at the start of the identifier.

Out of scope for the step: lettering, the knitr hook, and DOCX validation of the custom float (the filter is wired there but only HTML is asserted).

## Environment

- **Never leave `quarto preview` running during a work session.** A preview started from Positron reruns a render in parallel on every watched-file edit, in the same directory; the two processes fight over the intermediates `example.rmarkdown` and `example.knit.md`, and the command-line render fails on `cannot open file 'example.qmd'`.
  Telltale symptom: the first render after each edit fails, the retry succeeds.
  Check with `pgrep -a -f 'quarto.js preview'`.
- The output CSS is embedded as **percent-encoded** `data:text/css,`: a `grep` for `grid-template-columns` finds nothing, search `grid%2Dtemplate%2Dcolumns` or decode the blocks before inspecting.

## Notes

- The `{{< filetree >}}` shortcode has no known community equivalent: an original contribution, to document as such rather than treat as a reinvented wheel.
- The mcanouil extension directory requires a GitHub description, topics, a tagged release and an `example.qmd`: all four are already met, so submission costs almost nothing.
