# DESIGN: a documentation site under `docs/`, rendered by the extension itself

Decided with the user on 2026-11-07 in `/design`, scope A of the two the restatement offered.
Nothing is implemented yet: this note holds the decision and the measurements it rests on.

## The site is an ordinary website project under `docs/` consuming `hebstr-doc-html`

No project type is contributed, no extension is added, and nothing moves out of the repository.
`docs/` is what any consumer would build, which is what gives the layout-chrome variables their first consumer.

The four decisions the approval covers:

1. The reference moves out of `README.md` into `docs/reference.qmd`, and the README falls back to an entry point: badges, installation, a link to the site, licence.
2. `docs/_extensions` is a symbolic link to `../_extensions`. A `_quarto.yml` at the repository root is the named fallback, not the default.
3. The page set is `index.qmd`, `reference.qmd` and `examples.qmd`. No changelog page in this delivery.
4. The Pages URL serves the site at the end. `example.qmd` stays at the repository root as the self-contained artefact and is linked from the site, and the `pages.yml` flip is the last commit of the workstream.

## The reference moves because the README is where growth hurts

The user's deciding fact, given on 2026-11-07: the extension is meant to grow.
A reference that grows inside a 447-line `README.md` grows on a surface GitHub renders without a table of contents, without search and without a rendered result, which is what the three documented features of the theme need most.

The reference point reached in the cascade is the idiom of the dominant practice, for want of anything closer.
This repository has no precedent: it carries no `_quarto.yml` at all, which is why the probes of `tests/` were staged at the root until 2026-12-13, the extension lookup not walking up out of `tests/`; they now render in a temporary directory holding a copy of `_extensions/` (DESIGN-RENDER-PROBES.md).
The sibling `quarto-hebstr-book` gives the convention of a Quarto project sitting at an extension repository's own root, its `_quarto.yml` beside `_extensions/hebstr-book/`, but it carries no documentation site.
Four of Canouil's repositories give the arrangement itself, read on 2026-11-07: `README.md` at 22 and 25 lines over `Installation`, `Documentation` and `Licence`, the reference as an option table in `docs/reference.qmd`, the demo in `docs/examples.qmd` showing each source before its result, a root `example.qmd` kept as the multi-format artefact, and `docs` excluded from the template by `.quartoignore`.

What the decision trades away: a reader on the repository's front page no longer finds the reference there.
The apparently safer alternative, keeping the reference in both places, is the one `RECO-SHORTCODES-EXTRACTION.md` disqualifies by measurement in its section "Reopened": hand-synced copies drift, at 507 diff lines on `theme-base.scss` against hebstr-book on 2026-09-27.

## A symlinked `_extensions` resolves the format, the shortcodes and the assets

Measured on 2026-11-07 against quarto 1.11.9, on a throwaway website project in the session scratchpad whose `_extensions` was a link to this repository's own.
The render exits 0, `hebstr-doc-html` applies, and both shortcodes run for real: `filetree` emits its `ft-name` spans and its `ft-i-folder-base`, `ft-i-quarto` and `ft-i-yaml` icon classes, and `script` emits a `code-with-filename` block.

The comment in Canouil's `docs/_quarto.yml` asserts the opposite for a linked extension, and his shape is a link on `docs/_extensions/mcanouil/<name>` where this one links the whole `_extensions` directory.
His own answer is `_scripts/sync-extension.sh`, a copy taken before Quarto starts, which buys nothing here while the link resolves.

The weakest assumption of the decision is therefore that Quarto keeps following that link, tested today on the format, the two shortcodes and the assets.
If a later Quarto stops following it, the fallback is the root `_quarto.yml`, measured green the same day, and the copy script after it.

## Quarto does not look for an extension above a project root

Measured the same day on the shape the site would otherwise take: a project under `docs/` with the extension left at the parent root, no link, fails on `ERROR: Unable to read the extension 'hebstr-doc'`.
That is what makes the mechanism a decision rather than a detail.

## A root `_quarto.yml` works too and costs five probes of re-verification

Also measured on 2026-11-07: a `_quarto.yml` at the repository root with `render: [docs/*.qmd]` renders to `_site/docs/index.html` and generates a `_site/index.html` redirect of its own.
It leaves the probes working: a `.qmd` staged at the root, outside the `render:` list and rendered with the explicit `--to` the five probes all pass, lands beside its source rather than in `_site/`, with the theme applied.
It was rejected on blast radius alone: it turns the whole repository into a Quarto project, so five probes and two workflows change context for a result the link reaches with none.
Since 2026-12-13 the probes render outside the repository, so only the two workflows remain in that radius.

## Under `embed-resources: false` every asset the stylesheets name reaches the site

Measured the same day on the linked fixture: `site_libs/quarto-contrib/quarto-project/hebstr-doc/` receives `fonts/fonts.css` with its seven `.woff2` and `icons/code-icons.css` with its twenty `.svg`, both stylesheets linked relatively.
A relative `url()` therefore resolves beside the stylesheet that holds it, which is the argument of `DESIGN-CODE-ICONS.md` read on a website rather than on a document.
The `.woff` pairs do not travel, and have nothing to do there: `fonts/register.R` reads them from the extension directory, never from `site_libs`.

## A literal shortcode survives only the triple-brace escape

Measured on 2026-11-07 against quarto 1.11.9, over the three forms that look protective: inline backticks, a plain fence and a ```` ```markdown ```` fence all expand the call, and only `{{{< ... >}}}` reaches the page as text.
`README.md` carries five literal calls and `CHANGELOG.md` eight, none escaped, and all thirteen become live calls the day their prose moves into a `.qmd`.
That is also what killed the obvious changelog route: `{{< include ../CHANGELOG.md >}}` fails the render on `script shortcode: a path is required`.

## The site is its own demonstration, which is what disqualified atelier

`mcanouil/quarto-atelier` was fetched and diagnosed on 2026-11-07 at the user's request, after the four decisions were on the table.
It is designed for exactly this task, its own description reading "An accessible, brand-driven documentation-website project type for Quarto", MIT, created 2026-07-23, 0.11.0 published 2026-10-29, `quarto-required: ">=1.11.9"`, and `experimental` among its own topics.
Its `_extension.yml` contributes `project: type: website` with an `output-dir`, a `website:` block of defaults, `format: atelier-html`, and a `formats: html:` block carrying twelve SCSS files per scheme, its own syntax highlighting, its own grid, eight filters, one shortcode, fifteen `include-after-body` scripts and the defaults of five embedded extensions.

Rejected because it answers the task by replacing the theme.
Rendered by `atelier-html`, the site stops being the theme's own demonstration and the eight `$navbar-*`, `$sidebar-*` and `$footer-*` variables stay unreachable, its `html/chrome.scss` setting `$navbar-bg`, `$navbar-fg`, `$footer-bg` and `$footer-fg` from a layer Quarto evaluates first, as its own manifest says in a comment.
Two collisions sit behind that: it embeds its own `code-window` where hebstr-doc embedded 1.5.1 at the time, and its README states that two copies both run, and its floor of 1.11.9 would raise the repository's CI floor while leaving the published extension's `>=1.10.19` alone.

The hybrid was measured rather than argued, on a throwaway project type contributing a `format:` key: a `format:` written in the project's own `_quarto.yml` overrides the one the type contributes, `quarto inspect` answering `formats: ['hebstr-doc-html']`, the type's `website:` block still applying and its `formats:` block being dropped whole, the probe's own `toc-title` never reaching the page.
So the hybrid buys the `website:` defaults alone, around twenty lines of configuration the site writes anyway, and buys none of atelier's theme, scripts, filters or embedded extensions.

What the fetch leaves behind without the dependency: its `website:` defaults are a shopping list for `docs/_quarto.yml` (`llms-txt`, `back-to-top-navigation`, `page-navigation`, `repo-actions`, social metadata), and its `respect-user-color-scheme: true` is the open item of step 2 of `PLAN-FEAT.md`.

## The other rejected routes

- **The README keeps the reference and the site holds the demo alone.** Disqualified by the drift the section above measures, and because the site would then carry nothing the published `example.qmd` does not already show.
- **Do nothing.** The position this conversation opened on, and the one the user's growth fact closed on 2026-11-07.
- **`example.qmd` retires into the site.** Disqualified by `tests/fonts-svg.sh`, whose source-side condition is that document's own `source()` call, and by the artefact role Canouil's layout keeps for it.
- **A changelog page by inclusion.** Disqualified by the escape measurement above. If the page is wanted later, the two routes left are a pre-render that copies `CHANGELOG.md` and rewrites `{{<` into `{{{<`, or no page at all, the release bodies `release.yml` publishes already carrying each section.

## What stays open

- **Where the colour-scheme toggle lands on a website page**, measured 2026-11-16 on a navbar-only and a navbar plus sidebar fixture (quarto 1.11.9, headless chromium at 1440 and 600 px).
  `filters/toggle-position.html` acts only on a toggle Quarto floated itself, so on a navbar page the toggle stays in `.quarto-navbar-tools` and the format links stay in the margin.
  Before that fix the rail (`z-index` 1020) sat under the fixed navbar (1030) and covered the toggle (`elementFromPoint` returned the navbar title), and the links dropped an unstyled "Other Formats" list into the navbar, 180 px tall.
  Still unmeasured: a website page with a sidebar and no navbar (the floating toggle with the format links stacked under it), and a docs site with the footer.
- **The site must declare a navbar, a sidebar and a footer** for the eight chrome variables to be exercised at all.
  The fixture declared a navbar alone, and `#quarto-sidebar` and `nav-footer` were absent from its DOM.
- **The `filetree` sidecar is read from the project root**, which is `docs/` under the chosen mechanism, so a real demo of the shortcode needs its own `filetree.yml` there or a profile pointing `root: ..`.
  A second sidecar describing the repository tree would drift against the root one, so the demo takes a small tree of its own.
- **`.gitignore` needs `docs/_site/` and `docs/.quarto/`**: its existing `/_site/` and `/.quarto/` patterns are anchored at the repository root.
- **Whether the DOCX item of the backlog lands before or after the site**, the subtitle of `example.qmd` announcing a multi-format extension: what stays open is a DOCX worth reading in Word (PLAN.md, DOCX validation item).

## The order of implementation ends on `pages.yml`

Ordered by dependency, each step needing the one before it:

1. The content split: what leaves `README.md` for `docs/reference.qmd`, and what stays.
2. The site skeleton: `docs/_quarto.yml`, the three pages, the navigation, and the symlink.
3. The literal shortcode calls escaped as they migrate.
4. The chrome: the navbar, sidebar and footer declared, then the eight variables read on the compiled CSS.
5. `render.yml` gains the site render as a gate.
6. The README cut back to its entry point, once the site is complete and green.
7. `pages.yml` flips the published artefact, last.

Steps 1 to 6 land on `main` without touching Pages: `pages.yml` triggers on a push to `main` and on dispatch, and its render step names `example.qmd` explicitly, so the published demo stays what it is until step 7.
