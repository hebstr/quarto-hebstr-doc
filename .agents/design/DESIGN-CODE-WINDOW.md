# DESIGN-CODE-WINDOW.md

How hebstr-doc embeds `mcanouil/quarto-code-window` and what each upstream update owes.
The embedded copy carries no local patch (`AGENTS.md` « Release and git »); every adaptation lives on hebstr-doc's side.

## Wiring

hebstr-doc lists the embedded filters in its own html block of `_extension.yml`: an embedded extension's `contributes` is not applied by Quarto.
Two are wired: `main.lua` at `pre-quarto`, and `post-render.lua` at `post-render`, followed by `filters/code-fold-window.lua`.
The upstream `post-render.lua` moves the `cw-auto` marker from a code block to its window as `code-window-auto`, the class `theme-base.scss` and `icons/code-icons.css` select on; unwired, no window carries it and every window rule stops matching.

## Update from 1.5.1 to 1.11.0 (2026-12-14)

Upstream changes that reached hebstr-doc, each measured on `example.qmd` rendered at HEAD and after the update (Quarto 1.11.9):

- 1.7.0 requires Quarto 1.10.19, so hebstr-doc's `quarto-required` follows; the `typst-title-fix.lua` hot-fix is gone upstream.
- 1.9.1 builds the window at render (a `DecoratedCodeBlock` made by `main.lua`) where 1.5.1 built it at page load with a script wrapping every `pre.cw-auto`.
  - `{{< script >}}` lost its window: Quarto turns a `filename` into a window while reading the document, before shortcodes run, so the block the shortcode emits kept `filename` and `cw-auto` and nothing wrapped it.
    The shortcode now builds the `DecoratedCodeBlock` itself when it has a language, as `main.lua` does; a block with no language stays bare, as under the 1.5.1 script, which skipped a block with no `data-filename`.
  - A folded block (`code-fold`) came out as window, then `details`, then summary, title bar and code: the « Code » chip sat inside the dark window above a second icon (capture `new-light-fold.png`, scratch, not kept).
    Quarto applies the fold to the cell code after `main.lua` has wrapped it, so the fold lands inside the window node.
    `filters/code-fold-window.lua` lifts it back out at post-render: a `code-with-filename` Div holding a single `quarto-scaffold` Div that opens on `<details class="code-fold">` and closes on `</details>` becomes the scaffold holding the opener, the window, the closer.
    Upstream handles no `code-fold` (no rule or script names it in 1.11.0), so the case concerns any upstream user of `code-fold` with `auto-filename`.
- 1.6.0 adds `--code-window-bg` and `--code-window-title-bg`, and a `body.quarto-dark .code-with-filename .code-with-filename-file` rule (0,3,1) outranking hebstr-doc's title bar rule (0,3,0): in dark mode the bar took a `color-mix()` of the page instead of `$code-window-titlebar-bg`.
  `theme-base.scss` sets both variables to `$code-window-titlebar-bg` in `:root`, which beats upstream's `:where(:root)`.

Result: the 15 windows of `example.qmd` have identical computed class, parent, background, border, title bar and height to the 1.5.1 render in light and dark, and element captures of a folded block, the `script` block and a plain window are pixel-identical in both schemes (headless Chromium, 1280 px).
The DOCX output is unchanged but for the file tree listing the new test.

## Open

- A block with an explicit `filename` is absent from `example.qmd`, so its window was not compared.
- The highlighted-lines chip (`code-window-lines`) now mixes with `--code-window-bg`; no hebstr-doc page shows one, so its contrast against `$code-window-titlebar-bg` is unmeasured.
- The fold lift reads Quarto's private fold markup (`<details class="code-fold">` as the first inline, `</details>` as the last block); if Quarto changes it, the lift stops and the chip returns inside the window.
  `tests/test_code_fold_window.lua` pins the shape measured on Quarto 1.11.9, and `tests/code-window.sh` renders it.
- Reporting the `code-fold` nesting upstream is the user's call; an upstream fix would make the lift a no-op, and it would then go.

## What `tests/code-window.sh` rests on

Quarto folds the `{{< script >}}` block but not a plain fence carrying `.cell-code` (measured on Quarto 1.11.9), so the probe reaches the fold lift through the shortcode and renders without R; a knitr chunk's fold goes through the same lift, compared on `example.qmd` only.
Each assertion was checked red on 2026-12-14 against three mutations: `post-render.lua` unwired, `code-fold-window.lua` unwired, the shortcode returning its bare `CodeBlock`.
