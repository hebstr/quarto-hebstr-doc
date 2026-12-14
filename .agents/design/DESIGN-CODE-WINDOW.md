# DESIGN-CODE-WINDOW.md

How hebstr-doc embeds `mcanouil/quarto-code-window` and what each upstream update owes.
The embedded copy carries no local patch (`AGENTS.md` « Release and git »); every adaptation lives on hebstr-doc's side.

## Wiring

hebstr-doc lists the embedded filters in its own html block of `_extension.yml`: an embedded extension's `contributes` is not applied by Quarto.
Two are wired: `main.lua` at `pre-quarto`, and `post-render.lua` at `post-render`, followed by `filters/code-fold-window.lua`.
The upstream `post-render.lua` moves the `cw-auto` marker from a code block to its window as `code-window-auto`, the class `theme-base.scss` and `icons/code-icons.css` select on; unwired, no window carries it and every window rule stops matching.

## Update from 1.5.1 to 1.11.0 (2026-12-14)

Upstream changes that reached hebstr-doc, each measured on `example.qmd` and on a scratch document of edge cases, rendered at `c51d1f4` (1.5.1) and after the update (Quarto 1.11.9), then compared on the DOM after scripts, the computed styles and element captures:

- 1.7.0 requires Quarto 1.10.19, so hebstr-doc's `quarto-required` follows; the `typst-title-fix.lua` hot-fix is gone upstream.
- 1.9.1 builds the window at render (a `DecoratedCodeBlock` made by `main.lua`) where 1.5.1 built it at page load with a script wrapping every `pre.cw-auto`.
  - `{{< script >}}` lost its window: Quarto turns a `filename` into a window while reading the document, before shortcodes run, so the block the shortcode emits kept `filename` and `cw-auto` and nothing wrapped it.
    The shortcode now builds the `DecoratedCodeBlock` itself when it has a language, as `main.lua` does; a block with no language stays bare, as under the 1.5.1 script, which skipped a block with no `data-filename`.
    It builds none when the document turns code-window off (`extensions: code-window: enabled: false`), as under 1.5.1, whose script was then not injected; without that guard the block got a themed window no other block of the page had.
    The switch reaches the shortcode's `meta` merged with the format's default, as a boolean (measured); a YAML string, quoted `"false"` or bare `no`, reaches it as `Inlines` and never as a Lua string, while an unquoted `FALSE` is already a boolean (measured on Quarto 1.11.9, 2026-12-14), so the suite feeds its string cases as `Inlines`; a string turns the window off only when it reads `false` in any case, which is upstream's own coercion (`_coerce_scalar` of the vendored `schema.lua` takes `true` and `false` alone, and `Checker:enabled()` keeps code-window on for any other value).
    The shortcode's `booleans` table read `no`, `off` and `0` as off until the walkthrough of 2026-12-14, where upstream keeps its windows on those three and logs an `(E)`: the script block alone came out bare on a page of windows (measured on Quarto 1.11.9).
  - A folded block (`code-fold`) came out as window, then `details`, then summary, title bar and code: the « Code » chip sat inside the dark window above a second icon.
    Quarto applies the fold to the cell code after `main.lua` has wrapped it, so the fold lands inside the window node.
    `filters/code-fold-window.lua` lifts it back out at post-render: a `code-with-filename` Div holding a single `quarto-scaffold` Div that opens on a `<details>` whose class starts with the `code-fold` token and closes on `</details>` becomes the scaffold holding the opener, the window, the closer.
    Quarto writes the opener as `"<details" .. open .. style .. ">"` (`render_folded_block` in its `filters/main.lua`), so `code-fold: show` gives `<details open class="code-fold">` and a `.hidden` block `class="code-fold hidden"`; the first form of the lift matched `<details class="code-fold">` alone and left a `show` fold inside the window.
    Upstream handles no `code-fold` (no rule or script names it in 1.11.0), so the case concerns any upstream user of `code-fold` with `auto-filename`.
  - The lift reaches a window with an author-set `filename` too, whose fold 1.5.1 left inside it, Quarto building that window before folding: changed on purpose, so a folded block looks the same whether its file is named or not.
  - The lift does not read the code-window switch: with `enabled: false` it still moves a named fold out of Quarto's own `code-with-filename` Div, where Quarto puts the « Code » chip inside the file box (measured against `c51d1f4`).
    Kept by the user on 2026-12-14 (walkthrough of the filter): the chip then sits above every folded block of a page, named or not, and a gate would be a third reader of the switch at post-render, where its merge with the format default is unmeasured.
- 1.6.0 adds `--code-window-bg` and `--code-window-title-bg`, and a `body.quarto-dark .code-with-filename .code-with-filename-file` rule (0,3,1) outranking hebstr-doc's title bar rule (0,3,0): in dark mode the bar took a `color-mix()` of the page instead of `$code-window-titlebar-bg`.
  `theme-base.scss` sets `--code-window-title-bg` to `$code-window-titlebar-bg` in `:root`, which beats upstream's `:where(:root)`.
  `--code-window-bg` stays upstream's: the highlighted-lines chip mixes its text and ground from `currentColor` and that variable, and set to `$code-window-titlebar-bg` it put `rgb(27,27,27)` text on a `rgb(32,32,31)` chip in light mode.
  With upstream's value the chip measures 9.25:1 in light and 8.88:1 in dark, where 1.5.1 gave 4.05:1 and 1.11:1.

Result: the 15 windows of `example.qmd` have identical computed class, parent, background, border, title bar and height to the 1.5.1 render in light and dark, and element captures of a folded block, the `script` block and a plain window are pixel-identical in both schemes (headless Chromium, 1280 px).
On the edge cases, a `show` fold, a custom `code-summary`, an explicit `filename` without fold, `code-fold: false` and a document with code-window off holding no named fold render pixel-identical to 1.5.1 or within anti-aliasing (no channel off by more than 30); the folded explicit `filename` and the chip differ as described above.
The DOCX output is unchanged but for the file tree listing the new test.

## Open

- Code annotations (`# <1>`) in a folded block were not rendered or compared.
  The lift requires the window to hold the scaffold alone, so an annotation list placed beside it would leave that fold inside the window.
  A hand-written `.cell` Div does not stand in for an annotated chunk (2026-12-14): it lacks the `cell-annotation` Div knitr emits, and Quarto drops its first block whether the lift is wired or not, as at `c51d1f4`.
- The highlighted-lines chip overlaps the copy button at the right of the title bar, as it already did under 1.5.1.
- The fold lift reads Quarto's private fold markup (an opener `<details …class="code-fold…">` as the first inline, `</details>` as the last block); if Quarto changes it, the lift stops and the chip returns inside the window.
  `tests/test_code_fold_window.lua` pins the openers read on Quarto 1.11.9, and `tests/code-window.sh` renders them.
- Reporting the `code-fold` nesting upstream: deferred by the user on 2026-12-14, no date set. An upstream fix would make the lift a no-op, and it would then go.

## What `tests/code-window.sh` rests on

It renders two documents without R: a `.cell-code` fence folds only inside a `.cell` Div, so `code-window-probe.qmd` reaches the fold lift through a `show` fold and an author-named fold in such Divs and through the `{{< script >}}` block, and `code-window-off-probe.qmd` turns code-window off and holds a plain `sql` fence, the `script` block and an author-named fold, whose lift it pins.
The plain fence is upstream's half of the switch: the `script` block shows only the shortcode's reading and Quarto boxes the named fold whatever upstream decides, so without it a shortcode and an upstream reading the switch differently would both pass.
Its needles are markup (`<div class="code-with-filename`), never the bare class name, which `icons/code-icons.css` carries inline in every page.
Each of the nine assertions that predate the plain fence was checked red on 2026-12-14 against at least one of five mutations: `post-render.lua` unwired, `code-fold-window.lua` unwired, the shortcode returning its bare `CodeBlock`, the lift matching `<details class="code-fold">` alone, and the shortcode ignoring the `enabled` switch.
The two off-probe assertions were checked red again on 2026-12-14 after the named fold joined that document, its `code-with-filename` Div ending the former `assert no` on that class: the `script` one against the shortcode ignoring the switch, the fold one against `code-fold-window.lua` unwired.
The plain fence's `assert no` on `<pre><strong>sql` was checked red on 2026-12-14 against upstream's `main.lua` returning its filters without `check.guard` (in a scratch copy), its `assert yes` on `<pre class="sourceCode sql` staying green there, so the absence it guards is not a vanished fence.
The shortcode puts `cw-auto` only on a block it wraps in a window, as upstream's `main.lua` does, `post-render.lua` moving the marker off a window and never off a bare block: until the review of the probe on 2026-12-14 it marked every block, so the off page and a `script` block with no language kept an orphan `cw-auto`, inert today but the selector of 1.5.1's page-load wrapping.
The off probe's `assert no` on `cw-auto` was checked red against that former shortcode, the stylesheets carrying the marker nowhere (0 occurrences on the fixed page), and `tests/test_add_code_files.lua` pins both bare cases.
`tests/test_code_fold_window.lua` pins the two parts of the lift no probe reaches, the single-scaffold guard (a window holding a second block is left alone) and the loop bound (the window gets back two blocks), each checked red against its mutation the same day.
The review of that suite on 2026-12-14 added the two guards that stand against a change of Quarto's fold markup, which a probe cannot pin since today's markup passes them: the closer (a fold whose scaffold ends on another block is left alone, red with `closes_fold` removed) and the scaffold class (a window holding a single `cell` Div is left alone, red with the class test removed).
Its scaffold-without-a-fold case now ends on the closer, so the opener check decides it rather than the length guard (red with `opens_fold` returning true, green on the former two-block fixture).
Left unpinned on purpose: the `#inner < 3` guard, the `^` anchor of the opener pattern and its `RawInline`/`html` test, which can go together with the suite green; `render_folded_block` writes none of the shapes they reject.
