# RECO: standalone extraction of the `script` and `filetree` shortcodes

Output of the `/workflow:reco` run on 2026-09-27, and the input of the `/design` step of the PLAN.md backlog item "Move `script` and `filetree` out into standalone Quarto extensions".
The question, as the user put it: "Shortcodes maison de l'extension de format Quarto hebstr-doc : les garder embarqués dans l'extension de format, ou les sortir en extensions Quarto autonomes, chacune dans son dépôt versionné ? Laquelle et pourquoi, au regard des pratiques de la communauté Quarto, en particulier Mickaël Canouil, Emil Hvitfeldt et Garrick Aden-Buie". It asked to cover splitting, composition, styling hooks, dependencies between extensions, publication (quarto.org listing, Quarto Wizard) and versioning.
URLs were fetched in the session, `owner/repo` facts were read through `gh api` the same day, and local facts were measured on this machine the same day, unless marked "agent-reported".

## Reopened (2026-09-27): hebstr-book is to share hebstr-doc's theme and shortcodes, so the closure no longer holds

- The user reopened the item the same day, after the decision below, with a fact the reco had not weighed as live: `quarto-hebstr-book` (`~/Documents/packages/quarto-hebstr-book`) is to share hebstr-doc's theme and use the same shortcodes.
  This is the reopening trigger the decision named (a concrete consumer that does not install hebstr-doc), and it overturns the route "if hebstr-book revives, the cheaper route is to vendor `add-code-files.lua` from hebstr-doc" ("Why `script` stays").
- Hand copies already drift. Measured on 2026-09-27, lines starting with `<` or `>` in a `diff` of the two extension directories: `theme-base.scss` 507, `theme-dark.scss` 188, `theme-light.scss` 53, `fonts/fonts.css` 28; code-window 1.1.5 in hebstr-book against 1.5.1; `add-code-files.lua` 247 diff lines ("Local usage"); no `filetree` in hebstr-book, whose last commit is `9b347b7` (v0.3.0, 2026-07-07).
- The subject widens from two shortcodes to the theme: extracting `filetree` and `script` alone would leave three theme files drifting, and the `.filetree` rules live in hebstr-doc's `theme-base.scss`, so the shortcode would render unstyled under hebstr-book until they move into the extension.
- Routes for the `/design`, in the order agreed with the user on 2026-09-27:
  - A. hebstr-doc contributes the book project type, as hebstr-book's `contributes: project: project: type: book` does today, and a book renders with `hebstr-doc-html` plus its own settings (`embed-resources: false`, `grid`, `lightbox`, `number-sections`); hebstr-book retires, and the layout-chrome variables gain a consumer (PLAN-FEAT.md, step 4). Weakest assumption, untested: a project contribution can carry format settings for `hebstr-doc-html`.
  - B. Shared parts become standalone extensions embedded in both parents ("What the extraction of `filetree` carries into /design"); the theme would be compiled by path from the embedded copy, agent-tested on a flat `theme:` list only ("Mechanism facts" item 4).
  - C. A book project installs both extensions: the shortcodes already resolve under `hebstr-book-html`, but `filetree` renders unstyled and the theme keeps drifting.
- **The layout-chrome half left this item on 2026-11-07**, settled on its own in `/design` ([DESIGN-DOCS-SITE.md](../design/DESIGN-DOCS-SITE.md)): the documentation site under `docs/` consumes `hebstr-doc-html` as an ordinary website project, so route A no longer carries step 4 of [PLAN-FEAT.md](../plan/PLAN-FEAT.md) and the three routes above are weighed on the theme sharing alone.
  One half of route A's untested assumption was measured the same day, on a throwaway project type in the scratchpad: a `contributes: project:` block names the default format through its `format:` key, a `format:` written in the project's own `_quarto.yml` overrides it, and the contributed `formats:` block is then dropped whole. What stays untested is whether that block can carry settings for another extension's format.
- Hand copying between the two extensions is rejected rather than merely costly: it is what produced the drift above, and keeping it would make every hebstr-doc release a manual port.
- How route A's untested assumption is to be checked, agreed with the user on 2026-09-27: a throwaway book render in the session scratchpad, before any recommendation. Reading it off the Quarto schema is not enough, a project contribution being the one shape whose format settings nothing documents. If the assumption falls, route B takes the lead and C stays last.
- What the `/design` reads before opening its approaches, agreed the same day: hebstr-book's `_extension.yml` and its three `theme-*.scss`, to tell what belongs to a book (layout, grid, numbering) from what is drift; hebstr-book's consumers (`eds-avc` and one other project, both rendering in `hebstr-book-html` and calling neither shortcode, measured 2026-12-12; `eds-prise`, which "Local usage" names, dropped it on 2026-10-22); and step 4 of `PLAN-FEAT.md`, the `$navbar-*`, `$sidebar-*` and `$footer-*` variables that take effect only inside a project.
- Open: whether `quarto-hebstr-slide` (revealjs, its own `theme.scss`, last commits on 2026-09-20) is in scope. It is the question to put at step 1 of the `/design`.

## Decision (2026-09-27, superseded the same day by "Reopened"): nothing moves out, because publication is not a goal

- The user ruled in `/design` that publishing either shortcode (quarto.org listing, the mcanouil registry Quarto Wizard reads) is not a goal, and the item closed as covered by the top-level `contributes: shortcodes:` of `_extension.yml`; "Reopened" overturned the closure and not that ruling, the closure's rejection of an extraction having rested on there being no consumer outside hebstr-doc.

## Recommendation

- `script` stays inside hebstr-doc; `filetree` moves out to `hebstr/quarto-filetree`, re-embedded with `quarto add --embed`, only if publishing it is a goal, which "Decision" above ruled out.
- Confidence: medium. The mechanism facts are verified against the Quarto 1.10.18 source and a scratch render; the deciding input, the intent to publish, is the user's.

## Local usage (measured 2026-09-27)

- `script`: 83 calls over 7 documents in 7 consumer projects, all on hebstr-doc formats, plus 50 in the archived `eds-prise/.claude/archive/technique.qmd`.
- `filetree`: one live call (`md-nesrine/README.qmd`), plus `example.qmd` and the same archived document; `filetree.yml` sidecars in md-nesrine and eds-prise.
- The only copy outside hebstr-doc is `quarto-hebstr-book` (v0.3.0, last commit 2026-07-07): its own `filters/add-code-files.lua`, 247 diff lines away from hebstr-doc's, and code-window 1.1.5 embedded against 1.5.1 here.
  It also carries its own theme (`theme-*.scss`, `fonts/`), so extracting `script` alone would not stop that drift.
  eds-prise installs both extensions; its `misc/review` renders in `hebstr-book-html` and calls neither shortcode.
- No consumer `.scss` overrides a `$filetree-*` variable.

## Mechanism facts that constrain the design

1. **An embedded extension's own `contributes:` is never read: the parent has to reference its shortcode, by name or by path.**
   Two routes, both verified by scratch renders on 2026-09-27: **by name**, `contributes: formats: common: shortcodes: [hebstr/filetree]`, scoped to the parent's formats; **by path**, the parent's top-level `contributes: shortcodes: [_extensions/hebstr/filetree/filetree.lua]`, reaching every format as today. Discovery code, the mcanouil quote (quarto-cli #11768) and both renders: memory `reference_quarto_lua_shortcodes`.
   Not tested, and the first thing to probe if `filetree` ships standalone: which handler wins when the consumer also installs `hebstr/quarto-filetree` at the top level.
2. **No dependency key.** `share/schema/extension.yml` defines `title`, `author`, `version`, `quarto-required` and `contributes`; unknown keys are tolerated. Embedding into an extension that contributes no format is refused ("You can only embed extensions within an extension which itself contributes a format").
3. **Updates of embedded copies are manual.** `quarto update --embed` reinstalls, and `completeInstallation` removes the previous directory before moving the new one in, as measured for code-window on 2026-09-23.
   Dependabot does not see Quarto extensions. mcanouil's `quarto-extensions-updater` scans only top-level `_extensions/<owner>/<name>` and never passes `--embed` (agent reading of its source, not tested), and it needs a `source:` key, absent from the embedded code-window.
4. **A shortcode-only extension ships plain CSS** through `quarto.doc.add_html_dependency({ stylesheets = … })`, with no Sass step, so it cannot read a format's SCSS variables.
   The parent format can compile an embedded extension's `.scss` by path in its `theme:` list (agent-tested on a flat list only, not on the light/dark map).
5. `quarto add owner/repo/subdir` and `@tag` both work; an archive holding several extensions installs all of them after one prompt, with no way to pick.

## Community practice

- One extension per repo is the norm. Repos tagged `quarto-extension` on 2026-09-27: mcanouil 44, EmilHvitfeldt 37, gadenbuie 10 (`gh repo list --topic quarto-extension --source --no-archived`); agent-reported, all but tooling repos and installed dependencies hold one extension.
  Monorepos exist (`quarto-ext/typst-templates`, `andrewheiss/hikmah-academic-quarto`) and are the exception; gadenbuie's `countdown` keeps its extension under `quarto/` in the R package repo (`quarto add gadenbuie/countdown/quarto`).
- Composition varies and no tool updates embedded copies: `--embed` (e.g. `Robinlovelace/quarto-revealjs-science` embedding `grantmcdermott/clean`, agent-reported); a separate install by the consumer (`andrewheiss/hikmah` removed epigraphs on 2025-04-27, "This now lives in https://github.com/andrewheiss/fancy-epigraphs-quarto/tree/main", without re-embedding); a private copy: `mcanouil/quarto-mcanouil`, the code-window author's own format, carries `_extensions/mcanouil/_modules/code-window.lua` and `filters/code-window.lua` instead of embedding the standalone; or embedded copies re-declared by path in the parent's top-level `contributes: shortcodes:` (`thomas-fung/quarto-mq-revealjs-theme`, four of its seven embedded extensions, read through `gh api`).
- Shared Lua is vendored rather than embedded. `mcanouil/quarto-lua-modules` README: "They are meant to be vendored. Quarto ships no package manager for Lua, so an extension copies the modules it uses into its own `_extensions/<name>/_modules/` directory and commits them". Copies carry a `_dependencies.yml` (origin, version, licence, sha256 per file), a convention Quarto CLI does not read.
- A dependency between extensions is a README line plus, at most, a runtime probe: `EmilHvitfeldt/quarto-revealjs-editable` `has_arrow_extension()` looks for `_extensions/arrows/` and `_extensions/EmilHvitfeldt/arrows/`.
- Undocumented contracts: code-window's `docs/reference.qmd` mentions only "a marker class"; `cw-auto` is not named, and no other extension's source uses it (agent code search).
- Styling hooks: CSS through an html dependency everywhere. code-window's `style.css` opens with a `:root` block of 5 custom properties, icons and sizes only, and paints surfaces with `Canvas` / `currentColor`; countdown maps YAML options to `--countdown-*` properties (agent-reported). Configuration goes under `extensions.<name>` (mcanouil, "Always scope extension configuration under the `extensions` namespace").
- Versioning: mcanouil tags every release through the reusable `mcanouil/quarto-workflows` (bump PR, tag, `_extensions/` packaged as release assets), keeps a CHANGELOG and sets `quarto-required`; EmilHvitfeldt and gadenbuie tag sparsely (agent-reported). The LICENSE sits inside `_extensions/<name>/` so an installed copy carries it.
- Publication:
  - quarto.org: a PR to `quarto-dev/quarto-web` adding an entry (`name`, `path`, `author`, `description`) to `docs/extensions/listings/shortcodes-and-filters.yml`; requirements are a GitHub repo, a README describing installation with usage examples, and an open-source licence.
  - mcanouil registry (read by Quarto Wizard): a PR appending `<owner>/<repo>` to `extensions/quarto-extensions.csv`; checklist: repository description, topics, a release with a tag, `example.qmd` or `template.qmd`, only one extension or a set of extensions under `_extensions`. A weekly workflow also imports new quarto.org listings. Wizard updates an extension only if it installed it or `_extension.yml` carries `source: <owner>/<repo>`.
  - No file-tree extension exists in either registry (agent search); `add-code-files`, `include-code-files` and `code-window` are already listed.

## What the extraction of `filetree` carries into /design

- The `.filetree` and `.filetree-dynamic` rules of `theme-base.scss` move to the extension's CSS. They already read the five `--filetree-*` custom properties, which hebstr-doc's `:root` block sets from its SCSS variables; the standalone needs self-contained fallbacks, since `$code-background-color` and `$code-window-muted` do not exist outside the format.
- `icons/` and `MaterialIconTheme.LICENSE` move with it (already located through `PANDOC_SCRIPT_FILE`, so any install depth works), plus a LICENSE inside `_extensions/filetree/`; hebstr-doc's `LICENSE.md` inventory and its byte copy change.
- The luaunit tests and fixtures move; the new repo needs its own CI (luaunit, LuaLS, stylua, a render probe, a render being no test on its own), `example.qmd`, README, CHANGELOG and tags.
- hebstr-doc: `quarto add --embed hebstr-doc hebstr/quarto-filetree@<tag>`, the same manual `quarto update --embed` step code-window already has, and a choice between the two references of "Mechanism facts" item 1: the top-level path entry keeps today's all-formats reach, the `formats: common: shortcodes:` name entry scopes the shortcode to `hebstr-doc-*`.
- The `filetree.yml` sidecar departs from the `extensions.<name>` metadata convention on purpose (PLAN.md decision of 2026-07-20: metadata scalars are parsed as Markdown and mangle Lua patterns); keep it and say why in the README.

## Why `script` stays

- It overlaps two listed extensions (`shafayetShafee/add-code-files`, one tag in 2023 and no push since 2023-03-16, agent-reported; `quarto-ext/include-code-files`), so publishing it adds little.
- Its value is the undocumented `cw-auto` + `filename` hand-off to code-window. Standalone, it would depend on a code-window version chosen by each embedding format, across a repository boundary no test spans; mcanouil's own format copies code-window rather than embedding it.
- Every live consumer is on hebstr-doc. The one copy outside, hebstr-book, drifts on its whole theme, which a `script` extraction does not address; if hebstr-book revives, the cheaper route is to vendor `add-code-files.lua` from hebstr-doc with a recorded origin and version (the `_dependencies.yml` pattern), a route "Reopened" overturned the same day.
- Wherever it lives, the hand-off is asserted on this side since the walkthrough of 2026-10-29, by `tests/test_add_code_files.lua`: the `filename` attribute, the `cw-auto` class with `number-lines`, and the attribute name the JS reads, a rename on either side having left the whole suite green until then. What no test spans is the code-window side of it: no render probe under `tests/` calls `{{< script >}}`, and `example.qmd` is the one render that exercises the chain, on a bare call.
