# PLAN.md

## State

- Latest tag v1.14.0; versionary restarts at 0.1.0 (item below). Done items citing `CHANGELOG.md` read `git show dea4b11:CHANGELOG.md`.
- Blocker: the Word reading debt, PLAN-DEFERRED.md row of 2026-10-29, point (c).

## Open backlog

- [ ] DOCX validation: render `example.qmd` to `hebstr-doc-docx`, then run `render.yml` on both formats.
  - Only step 3 of DESIGN-DOCX-TEMPLATE.md « Cadrage d'implémentation » remains, and it is narrowed: `example.qmd` declares `hebstr-doc-docx` since 2026-11-14, with no mask, to test the download link of the HTML page.
  - Still owed: the masking of what makes no sense in Word, a captioned figure with subtitle, and the Word reading of `example.docx` (references included).
  - The user deferred the full step on 2026-09-15 for want of a ready file, with no due date.
  - Rejected: a Word-driven post-render script producing `example.pdf`, judged too heavy by the user.
  - Owed: `example.pdf` was last committed on 2026-11-14 (8dcefb7) and the DOCX output has changed since (d7434ad, title and subtitle sizes; two callouts added to `example.qmd` on 2026-11-19), so it is stale until the next hand export.
- [x] Toggle and format links in a fixed left rail (2026-11-14): `toggle-position.html` builds `.hebstr-rail` in the left page gutter, `theme-base.scss` styles it, DESIGN-HTML-CHROME.md holds its rationale and measurements and `CHANGELOG.md` records it.
  - Open: the rail's panel is barely distinct from the page in dark mode (same tint relation as the TOC panel), the rail between 768 and 1100 px and over a `.column-screen` block are unchecked, dark mode was not re-captured at 768 px and above after the page gutters were widened, and a capture taken after a scroll came out blank (headless artefact or not, unexplained).
  - Open below 768 px (geometry in DESIGN-HTML-CHROME.md): a page with no title block at all, and Firefox (it cannot start under the agent's sandbox), are unmeasured.
  - Open, pre-existing: from 768 to 1030 px the grid minimums exceed the window (a mobile viewport zooms out to 1030 px).
  - Phone fixes of 2026-11-19 (long URLs: `scrollWidth` 1247 px at 420 px before; filetree scroll): measured at 420 px, the tree also at 320 px, depth-2 tree only; Firefox and Safari not run; no probe covers either.
  - Open: the floating toggle of a page with Quarto's own sidebar, at 768 px and above, keeps Quarto's text colour (unmeasured).
  - Noted by the walkthrough of 2026-11-16, left as is: the format list has no accessible name (`h2` hidden), each link naming itself and the rail now being a region.
  - Open: a website page with a sidebar and no navbar is unmeasured; no probe covers the rail.
- [x] Wide screens scale instead of centring (2026-11-14): `theme-base.scss` sets `html { zoom: calc(100vw / 1440px) }` from 1440 px up, 1440 px being where the px grid (`body-width` 1000 + `margin-width` 450 + gutters) saturated, 1438 px measured; `CHANGELOG.md` records it.
  - The grid then moved the same day to `sidebar-width` 0, `body-width` 950, `margin-width` 500 and page gutters of 4.5 rem; the saturating width is now near 1488 px (computed, not measured), so the zoom keeps the CSS viewport at 1440 px and the text column stays compressed, with no bands.
  - Rejected: the grid in `rem` with a vw-scaled root, Quarto hardcodes `- 50px` in about twenty grid variables and Sass refuses `px` and `rem` together.
  - Open: Firefox and Safari are untested, the rule rests on typed arithmetic in `calc()`; where unsupported it is ignored and the page keeps the fixed centred layout.
  - Open: `100vw` includes the scrollbar width.
  - Open: the glightbox SVG rule of `theme-base.scss` (`width: 90vw; height: 90vh`) may overflow under the zoom above 1440 px (`lightbox: false` is the default, so only a consumer enabling it); settled by a capture of a lightboxed SVG at 2560 px.
  - `PLAN-FEAT.md`'s `.column-screen` item now scales with the page above 1440 px.
- [x] The table of contents follows the active heading (2026-11-15): `filters/toc-follow.html`, wired in `include-after-body`, centres the last `a.active` of `#quarto-margin-sidebar` on the window's vertical middle at each `quarto-sectionChanged`, on load and on a `#hash` link; `CHANGELOG.md` records it.
  - Open: above 1440 px `theme-base.scss` caps `.sidebar.margin-sidebar` alone; the left `#quarto-sidebar` keeps Quarto's `max-height: 100vh` in layout pixels.
  - Fixed 2026-11-16 (reported by the user: the active entry ran ahead of the page at a page zoom above 1): Quarto picks the active heading with `window.pageYOffset >= section.offsetTop - 200`, and under `html { zoom }` the first is in screen px, the second in layout px; `toc-follow.html` now overrides `offsetTop` on the sections of the TOC (rect top plus `pageYOffset`) and `body.offsetHeight`, only while the zoom is not 1, the getters reading the zoom at each call.
  - Walkthrough of 2026-11-16 (3 accepted, 1 deferred, 1 noted, 2 rejected): `follow` reuses `pageZoom()`; off zoom 1 `body.offsetHeight` is `(native - 1) * zoom`, the native value being an integer, so at a fractional zoom Quarto's bottom-of-page test never fired and the last section stayed inactive (red at 1700 and 1850 px of 12 widths, green after); the `offsetTop` override is `configurable: true`, a duplicate id throwing `TypeError` on the second link.
  - Rejected: centring on the window's middle is the panel's middle (measured: panel `top: 0`, window-tall); listeners before `alignScrollSpy()`, Quarto's own `sections` map throwing first.
  - Open: the two undocumented reads of Quarto are watched by no probe (PLAN-DEFERRED.md, 2026-11-16); the CDP driver `m12.mjs` (`PATCH=1`) sits in `.agents/screenshots/tocprobe/`.
  - Open: the `smooth` branch is not measured (headless virtual time runs no scroll animation); Firefox and Safari are untested, the cap resting on the same typed arithmetic as the zoom rule; the panel hidden by `hideOverlappedSidebars` and the page below 768 px are not run; no probe covers it, as for the rail.
- [x] Light and dark figure pairs (2026-11-16, for `eds-prise`, whose `.agents/design/DESIGN-RENDU.md` « Dark figures » holds the design): `filters/figure-pair.lua`, HTML `post-quarto` only, covered by `tests/test_figure_pair.lua`, `tests/figure-pair.sh` and a `render.yml` step; `CHANGELOG.md` records 1.13.0 and 1.13.1.
  - Open: `lightbox: true` was not run on a pair.
- [x] Inline white remapped in dark `gt` tables (2026-11-16, for `eds-prise`, whose `.agents/design/DESIGN-RENDU.md` « HTML tables » holds the design): a rule after the `.gt_striped` block of `theme-dark.scss` sets `.gt_row` and `.gt_group_heading` carrying `background-color: #FFFFFF` inline, without an inline `; color:`, to `--primary-surface`; `README.md` and `CHANGELOG.md` (`## 1.13.2`) record it.
  - No `i` flag: `gt` normalises `white`, `#ffffff`, `#FFF`, `#fff` and `WHITE` to `#FFFFFF` (measured).
  - Open: `gt` 1.4.0 not run here; the reader has no CI probe (`gt` is not a CI dependency).
- [x] A `gt` table wider than its column is scaled as a block (2026-11-16, for `eds-prise`, `DESIGN-RENDU.md` « HTML tables »): `filters/gt-fit.html`; `CHANGELOG.md` records it under 1.14.0, rationale, measurements and what stays untested in DESIGN-GT-FIT.md.
- [x] HTML title block compacted (2026-11-18): `partials/title-metadata.html`, wired as `template-partials` in `_extension.yml`, lists the authors on one line with a superscript number per affiliation, each affiliation written once; `theme-base.scss` sets the title in 1.5 rem and the subtitle in 1.25 rem; `CHANGELOG.md` records it under 1.14.0.
  - Open: `example.qmd` declares no `affiliations` and no probe names the partial, so the `by-affiliation` loop, the shared-affiliation case and the numbering are rendered by nothing local.
- [ ] Accessibility audit: WCAG AA contrasts on `$primary` and callouts, focus visibility, heading structure.
  - Instrumentation awaits arbitration at step 1 of PLAN-FEAT.md.
  - The `code` part closed on 2026-11-07: ten unstyled token classes now take a colour.
  - Accepted side effect: a SQL type name (`CAST(x AS INTEGER)`) takes the numeric colour.
- [ ] Visual regression tests: HTML snapshots or Playwright screenshots in CI.
- [ ] Documentation site under `docs/`, scope A decided with the user on 2026-11-07 (DESIGN-DOCS-SITE.md holds the seven steps, ending on the `pages.yml` flip).
- [ ] Spawn the comment-threading post-render without Quarto's Python resolution (raised from `eds-prise` on 2026-10-28).
  - Cause: Quarto resolves an interpreter for a `.py` entry only, so a stale `QUARTO_PYTHON` prints two WARN lines per render (memory `reference_quarto_r_env_var`).
  - Cure: make `scripts/thread-docx-comments.py` an extensionless executable keeping its `#!/usr/bin/env python3`.
  - Measured on quarto 1.10.19: zero warning, and `QUARTO_PROJECT_OUTPUT_FILES` still reaches the script.
  - Constraints: the entry path keeps a slash (a bare basename fails with `Failed to spawn`); it then runs under the `PATH`'s `python3`, so it stays stdlib only.
  - Sites to change: its docstring, the comment naming it in `filters/collab-comments.lua`, the `post-render` block of `README.md`, `SCRIPT` in `tests/thread-docx.py`, each consumer's `_quarto.yml`.
- [x] Render probes in a temporary directory (2026-12-13): each `tests/*.sh` renders in a `mktemp -d` holding a copy of `_extensions/` and its fixture; DESIGN-RENDER-PROBES.md holds the shape.
- [ ] Options schema `_schema.yml` (decided with the user on 2026-12-13, the extension being meant for other users in time), on the model of `mcanouil/quarto-code-window`, whose filter validates the options at render against a Quarto Wizard v2 schema.
  - The schema can describe options, shortcodes, formats, attributes, classes and projects; the two MIT validation modules already sit in the embedded code-window's `_vendor/`.
  - Deferred by the user on 2026-12-13 at the approval step of its `/design`, with no date set: nothing was decided, and the premise records listed below stay as they are.
  - Measured by that `/design`, for reuse when it resumes:
    - the v2 `options` section reads only `meta.extensions.<name>` (`extract_meta_options` in the vendored `schema.lua`), and hebstr-doc declares none; `collab-comments` is top-level metadata, reachable at most through `formats`, whose keying for a custom format name is unchecked;
    - `shortcodes` takes a positional argument and named attributes, so `script` and `filetree` fit; the SCSS variables, `filetree.yml`, the `anx` labels and Quarto's own `light-content` and `dark-content` have no section;
    - both shortcodes already validate their attributes at render (`known_kwargs`, `to_bool`, `to_mode`, the `warn` helper), so the new gain is editor completion;
    - Quarto Wizard 3.6.3 looks for `_schema.yml` under `_extensions/<owner>/<name>` or `_extensions/<name>` (read in its bundle); completion in a consumer `.qmd` is untested;
    - `quarto pandoc lua` reads a `_schema.yml` through `pandoc.read`, so a luaunit test can compare its attributes with `known_kwargs` (scratch trial).
  - Proposal left unapproved: a descriptive schema, `shortcodes` only, no render validation, nothing vendored, the premise kept until a milestone (first consumer outside the user's projects, or a listing request).
    Rejected in it: vendoring the validator (3,587 lines across four modules, and diagnostics leave the `warn` prefix); requiring from code-window's `_vendor/`, a private layout `quarto update --embed` replaces whole.
  - Owed: `/design`, which must first settle the « no consumer but its author » premise this intent reopens, in every record stating it: DESIGN-FILETREE-PROFILES.md, the publishing ruling of RECO-SHORTCODES-EXTRACTION.md, the public-API passages of PLAN-FEAT.md, the install-route row of PLAN-DEFERRED.md, memory `feedback_review_severity_hebstr_doc`.
- [ ] Migrate the French sections of DESIGN-DOCX-GT-WIDTH.md to English, in a conversation of its own.
- [ ] Move `script` and `filetree` out into standalone Quarto extensions (reopened 2026-09-27, widened to sharing the theme with `quarto-hebstr-book`).
  - Next: `/design` in a new conversation; its brief is the « Reopened » section of RECO-SHORTCODES-EXTRACTION.md.
  - A standalone `script` must carry the two `script` decisions below. The Naming decision anticipates an extraction.
- [ ] Release through versionary, changelog generated, numbering restarted at 0.1.0 (DESIGN-RELEASE.md, 2026-12-14; tool reading in `~/dotfiles/_meta/notes/dev/versionary-reco.md`).
  - Done in the working tree: `version.txt` and `version:` at 0.0.0, `versionary.jsonc` with `bootstrap-sha` `dea4b11`, `CHANGELOG.md` cut to one `## Unreleased` line, the `release` job in `render.yml`, `release.yml` removed, `AGENTS.md` « Release and git » and « SCSS » rewritten.
  - The takeover commit carries the footer `Release-As: 0.1.0`.
  - Owed to the user: delete the 25 tags `v0.9.0` to `v1.14.0` and their 23 GitHub Releases before any release; turn on « Allow GitHub Actions to create and approve pull requests » (`can_approve_pull_request_reviews` reads `false`); push; squash-merge the `chore(release): v0.1.0` PR.

## Binding decisions

### DOCX

- **A layout row stops being a table** (2026-10-25, `/design`): a pre-quarto filter strips the five layout keys, so Quarto builds no table.
  - Measurements, four rejected routes and open points: DESIGN-DOCX-GT-WIDTH.md « A layout row of several cells stops being a table in DOCX ».
- **Every one-cell float wrapper is unnested, figures included, and a panel float's caption is styled from the body** (2026-10-25, `/design`).
  - Measurements and four rejected routes: DESIGN-DOCX-GT-WIDTH.md « Every float wrapper of one cell goes, figures included ».
- **A loose list item takes the style `List Item`, `Normal` stays bare** (2026-10-24, `/design`): Pandoc writes a loose item with `w:numPr` and no `w:pStyle`, so it fell through `Normal` to the 12 pt `docDefaults` against 11 pt prose.
  - Routes: DESIGN-DOCX-TEMPLATE.md « A loose list item takes a named style ».
- **No mechanism attaches every DOCX element to its style** (2026-09-15), qualified by the decision above: the template already puts prose in `Body Text` and `First Paragraph`, only `flextable` cells stay `Normal`.
  - Routes: DESIGN-DOCX-TEMPLATE.md « La prose a déjà son style propre ».
- **DOCX batch of 2026-09-15** (checked in Word on 2026-09-15 and 2026-09-16): mechanisms in `CLAUDE.md` at `b28c41a`, styles in DESIGN-DOCX-TEMPLATE.md.
  - Abandoned: a table caption left alone at the bottom of a page (2026-09-16, judged non-essential by the user).
  - Rejected when porting the Word retouches to `tools/build_template.py`: the 13 `autoRedefine`, a fixed size on `Hyperlink`, the French decimal and list separators, everything Pandoc ignores (font size, `customXml`, localised ids).
  - Word had removed the Calibri `altName`; the script keeps it.

### HTML and syntax

- **Python's rendered colours follow the editor, new hexes included** (2026-11-07, corrected and reversed 2026-11-08; DESIGN-PYTHON-SYNTAX.md): the palette went from seven hexes to eleven.
- **The code window's language icon has its key set written once** (2026-11-07; DESIGN-CODE-ICONS.md « The key set lives once, the gate being the pseudo-element's own `content` »).
  - The selector also reaches the folded chip of `{{< script >}}`; an ordinary `code-fold` chip stays out so no reader meets two icons.
  - The icon briefly replaced the language word and the user reversed that the same day: the names show (note section « The icon stood in place of the language word, decided and reversed on 2026-11-07 »).
- **Adaptive figures use native `renderings`** (2026-07-20, replacing the home-made filter of 2026-07-07): the cell emits one plot per mode and the body class selects one at runtime.
  - The lightbox still works: the anchor `href` points at a `*_files/*.svg` deleted under `embed-resources`, but Quarto rewrites the source at runtime and the modal loads a `data:` URI (verified headless).
  - Cost: `renderings` is incompatible with cell crossref options, the fenced div is mandatory, the output carries two SVGs.
- **Quarto Brand is rejected**: experimental, no DOCX coverage. Revisit through a `_brand.yml` override in consumers.
- **Typst is dropped** (2026-09-29, the user: a reader wanting a PDF exports it from the Word output).
  - Kept on purpose: `icons/typst.svg`, the `typ` keys of `filetree.lua` and `typ = "typst"` in `add-code-files.lua`. They qualify input files a consumer may carry (`~/admin/pro-ordo`), not an output format.

### Shortcodes and dependencies

- **`{{< script path >}}` is autonomous**: it reads the file and emits the final code block, wrapped in its window node when it has a language. A post-quarto Div filter was tested and abandoned, Quarto not sending shortcode-produced Divs back through the filter chain. Details: `CLAUDE.md` at `b28c41a`.
- **`{{< script >}}` outputs only in HTML** (2026-09-10): an `is_format("html:js")` guard opens the handler.
  - Rejected: wrapping the output in a `.content-visible when-format="html"` Div. It still reads the file and registers the JS everywhere, adds a Div level the code-window contract must cross, and depends on an unfixed order between Quarto's conditional filter and the extension's pre-quarto filters.
  - Rejected: asking the consumer to wrap the call, which touches the document.
  - Fragile hypothesis: it holds while an external script listing has no place in print. If a consumer wants a code annex in PDF, the guard becomes an attribute (`formats=`).
- **`filetree.yml` is the only configuration source** (2026-07-20): the frontmatter fallback went, Pandoc parsing metadata scalars as Markdown and mangling Lua patterns (`__pycache__` becomes `pycache`).
  - The sidecar reads every key but `paths` as raw text; `paths` goes through `pandoc.read`, where inline Markdown is the point.
- **Named `filetree` profiles** (2026-09-26, shipped in v1.6.0): `filetree.yml` holds top-level profiles only, `default` for the bare call.
  - Rationale, rejected shapes and the migration list (still holding the `eds-prise` and md-nesrine sidecars): DESIGN-FILETREE-PROFILES.md.
- **code-window moved from 1.1.5 to 1.5.1** (2026-09-23): upstream behaviours accepted, except the cell-output look. `.cell-output > pre` keeps its dark ground, and the `default`-titled window on a merged output is accepted.
  - Mechanisms, the measurement behind the acceptance and the per-chunk way out (`collapse: false`): `CLAUDE.md` at `b28c41a`, section « SCSS architecture ».
  - Rejected: staying on 1.1.5, which keeps the fictitious `default` language glued to outputs; hand-copying the clone, which leaves the `--embed` precedent.
  - Fragile hypothesis: the `cw-auto` contract `{{< script >}}` depends on. It broke silently at 1.9.1 (2026-12-14) and `tests/code-window.sh` now renders both sides (DESIGN-CODE-WINDOW.md).
- **code-window moved from 1.5.1 to 1.11.0** (2026-12-14): Quarto 1.10.19 becomes the minimum, `post-render.lua` is wired, the `script` shortcode builds its own window unless the document turns code-window off, `filters/code-fold-window.lua` lifts every `code-fold` out of its window, and `--code-window-bg` stays upstream's; on `example.qmd` the 15 windows keep the computed styles of 1.5.1 and three element captures are pixel-identical.
  - Measurements, the adaptations, the edge cases compared against 1.5.1 and what stays open: DESIGN-CODE-WINDOW.md.
- **Naming**: the `-doc` suffix leaves room for other `hebstr-*` extensions (rename from `quarto-hebstr` done 2026-04-28).
- **`fonts/register.R` stays out of the README** (2026-08-01): the user sources it from their own consumers. Do not reintroduce it as a fix for an oversight.
  - The removed passage published `source(Sys.glob(c(...))[1])`: an unmatched glob gives `character(0)`, `[1]` gives `NA`, and `source(NA)` fails at every R session. Any rewrite keeps an `if (length(found))`.
