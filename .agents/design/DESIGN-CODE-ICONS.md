# DESIGN-CODE-ICONS.md : a language icon in the code window's title bar

Decision of 2026-11-07, approved by the user the same day. HTML only.

## The icon is delivered by a stylesheet, not by a filter

`_extensions/hebstr-doc/icons/code-icons.css` joins the `css:` list of the `html:` block beside `fonts/fonts.css`, and carries one `background-image: url("<icon>.svg")` per `data-filename` value, on the `::before` of the title bar's `<strong>` (the host is the bar's `pre` since 2026-11-07, see « The icon stood in place of the language word, decided and reversed on 2026-11-07 », and the base rule added that day reaches the glyph through `mask-image` instead).
The geometry (box size, gap, baseline, and any per-icon `background-size`) lives in `theme-base.scss`, where every rule of this theme lives.
The split is the one `fonts/fonts.css` already draws: a url-bearing declaration sits in a plain CSS file in the asset's own directory, because an SCSS layer is compiled into Quarto's bootstrap bundle elsewhere on disk and a relative `url()` would not survive the move.
The three theme files carry no `url()` at all for that reason, and this file is the second instance of the same rule rather than a new convention.

Measured on 2026-11-07 against quarto 1.11.9 on a copy of the extension under the scratchpad: `url("python.svg")` and `url("console.svg")` in such a file come back in the output as two `data:image/svg+xml;base64` payloads that decode byte-for-byte to the vendored icons, and with `embed-resources: false` Quarto links `_extensions/hebstr-doc/icons/code-icons.css` instead, so the relative url resolves beside the CSS whatever level the install route inserts above it.
That is also what keeps the file clear of the "An extension asset is never reached by a project-relative path" rule of `AGENTS.md`: the path is relative to the stylesheet, never to the project.

The 20 candidate icons, `python`, `r`, `lua`, `console`, `javascript`, `yaml`, `json`, `markdown`, `quarto`, `typst`, `database`, `git`, `css`, `html`, `sass`, `svg`, `xml`, `toml`, `rust` and `document`, weigh 9 857 bytes raw (`du -cb` over those twenty, 2026-11-07), about 13.5 KB once inlined, and they ship on every document whether it holds a code block or not, the precedent being the 110 KB Font Awesome face that `fonts/fonts.css` inlines whether a callout appears or not.

## The rule keys on `:has()` because the filter route buys only the bytes

The hypothesis the design opened on, an inline custom property on the `[data-filename]` wrapper cascading into the bar, is false, measured on a real render and a `--dump-dom` pass of the same page on 2026-11-07.
Under code-window 1.5.1, server-side an auto block is `div.code-copy-outer-scaffold > div.sourceCode[data-filename] > pre.cw-auto`, with no title bar at all; code-window's injected script then inserts `div.code-with-filename` where the scaffold stood and moves the scaffold inside it, so `[data-filename]` ends up a **descendant** of that wrapper and a sibling subtree of the bar, never an ancestor of the `<strong>`.

`:has()` reaches across that sibling subtree, verified by `getComputedStyle` on a static replica of the post-JS DOM: both `.code-with-filename.code-window-auto:has([data-filename="python"]) .code-with-filename-file pre strong::before` and the `> .code-copy-outer-scaffold >` child form resolve their `content` and their `background-image`.
So the keying needs no Lua, and a filter wrapping each block in a Div would exist only to deliver a URL a stylesheet can already name.
The selector weighs (0,4,3) against the (0,3,3) of code-window's own `strong` rule in its `style.css`, so it wins outright rather than on source order.

## The contract rests on two undocumented upstream shapes

The rule matches only while Pandoc writes a CodeBlock's `filename` attribute as `data-filename` on the `div.sourceCode`, and code-window labels the wrapper of an auto-labelled block `code-window-auto`.
Both are measured as installed, quarto 1.11.9 and the embedded code-window 1.5.1 (`version:` of its `_extension.yml`).
Re-measured on code-window 1.11.0 (2026-12-14): the wrapper is built at render and its `post-render.lua` sets `code-window-auto`, `[data-filename]` still sits inside the wrapper beside the bar, and the icons render pixel-identical (DESIGN-CODE-WINDOW.md).
If either moves, every rule of the file stops matching at once and every bar returns to the uppercase word it carries today, silently.
Since 2026-12-14 `tests/code-window.sh` asserts the `code-window-auto` half; nothing watches the `data-filename` half; the backlog's visual non-regression item is what would.

## The icon prefixes the label rather than replacing it

The repository's own precedent is one layer away: `filetree`'s entries carry the icon on `.ft-name::before` and keep the name, and `CLAUDE.md` (at `b28c41a`) classes the filetree box and the code window as the same editor chrome, which is also the convention both imitate, icon plus name.
Keeping the text makes the fallback and the failure mode identical and free, all three landing on exactly today's bar: a language with no vendored icon, the `default` label, and an upstream rename of either shape above.
Replacing the word was the request's own wording and is reachable without losing the accessible name, by clipping the text rather than hiding it; what disqualified it is a document that would show a python logo beside the word `JULIA`.

## Three routes rejected

- **A post-quarto filter wrapping each block in a Div with an inline `--cw-icon`**, `filetree`'s mechanism transposed. Disqualified by the measurement above: `filetree` reads the SVG from Lua because its key set is unbounded, any file name on disk turning up, where a code block's key set is bounded and small. The filter would carry a new file, a Div around every code block, an explicit fallback branch and its luaunit cases, for a keying a selector already does.
- **Data URIs re-encoded by hand into `theme-base.scss`**, iterated by `@each`. Disqualified as a second copy of a vendored upstream asset set, with nothing to catch its drift against the refresh command recorded in `icons/MaterialIconTheme.LICENSE`.
- **A relative `url()` in the SCSS itself.** Disqualified by the reason `fonts/fonts.css` exists: the compiled bundle sits in Quarto's own output tree, so the path would resolve against neither the extension nor the project.

## What the implementation landed, 2026-11-07

The per-icon `background-size` is keyed on the glyph's ink fraction rather than on the `viewBox` family, that being what the measurement found: `getBBox` over the twenty icons in headless chromium on 2026-11-07 puts `console.svg` at 0.875 of its box and `javascript.svg` at 0.75, both `0 0 16 16`, so the family is not the discriminant.
Four sit at 0.75, `css`, `html`, `javascript` and `sql`, and `log` alone at 1.0 takes `88%`, against a mode of 0.875 that eleven of the twenty sit on exactly; the fifteen left uncorrected run from 0.8125 (`markdown`) to 0.896 (`git`), which is 13.0 px to 14.3 px against the mode's 14.0 on this box, so `contain` serves them all within a pixel.
Only three of those four carry the `117%` the measurement would give them: the user removed `sql` from the selector list by hand on 2026-11-07, so `database.svg` renders at `contain` like the uncorrected fifteen. The measurement stands and was re-derived that day, `database.svg` answering 0.75 on its `0 0 32 32` box, so the key's absence is a preference about how that glyph reads rather than a correction the list lost: restoring it from the ink fraction alone is exactly the move to not make.

## The delivered form is reopened on its one silent failure mode, 2026-11-07

Superseded the same day by the section below, which holds the decision; what follows is the state of the question at the reopening, and its two measured alternatives.

Two forms were measured the same day, each against the shipped one, by pixel comparison of a real `example.qmd` render under headless chromium, the two scaled icons (`css`, `log`) and a bar with no icon added as clones so every branch is exercised.

- **`content: var(--code-icon) / ""`**, the icon carried as replaced content, self-gated by the `var()` fallback: no key list anywhere, since an unset property makes `content` compute to `none` and the pseudo is never generated. Measured identical on the three bars of `example.qmd` (0 differing pixels of 460 800) and **not** identical on the corrected icons: `css` ink comes out 17×18 px against 14×14, `log` 10×10 against 12×12, because `transform: scale()` rasterises at the box size and resamples where `background-size` rasterises at the final size. Rejected on that.
- **`--code-icon` consumed by `background-image`, gated by `@container not style(--code-icon: initial)`**: no key list either, painting untouched, so the two `background-size` corrections stand as they are. Measured **0 differing pixels of 792 000, then of 900 000 with a bar carrying no icon**. Its cost is reach: container style queries are Baseline newly available since 2026-05-19 (Chrome 111, Safari 18, Firefox 151), where `:has()`, which the delivered form already needs, is widely available. A browser without them drops the block and shows exactly today's bar, which is the fallback this note already accepts.

## The key set lives once, the gate being the pseudo-element's own `content`, 2026-11-07

Decided with the user the same day the form was reopened, and implemented at once.
`icons/code-icons.css` is the only file naming a key: each of its twenty rules carries `content: ""` beside its `background-image`, and the geometry rule of `theme-base.scss` loses its union selector to become `.code-with-filename.code-window-auto .code-with-filename-file pre strong::before`, carrying every declaration of the box and no `content` at all.
A `::before` exists only where some rule gives it content, so an uncovered bar generates no pseudo-element and the geometry rule costs it nothing: the fallback is today's bar by construction rather than by resemblance.
Measured on a static replica of the post-JS bar under headless chromium 157.0.8103.38: a covered bar answers `content: ""`, a 16.25 px box and its url resolved beside the key file, while a bar reached by the geometry rule and by no key rule answers `content: none` and leaves its `<strong>` at 57.8 px in a 19 px bar, byte for byte what a bar matching no rule at all measures, against 85.8 px in a 20 px bar covered.
The rule keeps the three `background-*` longhands rather than the `background` shorthand, which would reset the `background-image` the other file sets.

The two `background-size` corrections keep their own short key lists in `theme-base.scss`, and they are not the key set: a key missing there mis-sizes an icon by a pixel, where a key missing from the union used to blank a bar or open an empty box.

The split of the first section is unchanged, and one declaration bends it: `content` is neither a url nor geometry, and it sits with the key it gates.
The painted declarations keep their values and their cascade order, which is what makes the change invisible to a reader.

### Why not the two forms the reopening left standing

- **`--code-icon` consumed by one geometry rule, gated by `@container not style(--code-icon: initial)`**, the form measured identical to the pixel and the one the reopening was written around. Disqualified on a measurement the reopening had not run: a relative `url()` carried by a custom property resolves against the **document**, not against the stylesheet declaring it, measured under the same chromium on a property declared one directory down and resolving to the document's own directory. Under the format's `embed-resources: true` Quarto rewrites the url into a data URI, which is why a real render came out clean; under the `embed-resources: false` override `README.md` documents for a website, every icon would point at a path that does not exist. That is the hazard of the "An extension asset is never reached by a project-relative path" rule of `AGENTS.md` read one level down, so the form trades one silent failure for another, and its reach cost never had to be weighed.
- **A seventh CI probe comparing the two key sets.** Disqualified as paying maintenance forever, a script parsing SCSS included, for a defect the form above deletes outright.

### What the form rests on

No other stylesheet may generate `.code-with-filename-file pre strong::before` (the host is the bar's `pre` since the section « The icon stood in place of the language word, decided and reversed on 2026-11-07 », so read this clause on `pre::before`).
Code-window 1.5.1 generates content on `.code-with-filename-file::before` under its `macos` style and on `::after` under its `windows` style, never on that `strong`, read in its own `style.css` on 2026-11-07.
If an upstream release did, every uncovered bar would open an empty 16 px box: visible on the first render rather than silent, and the same class of breakage as the two undocumented shapes the sections above already name.

## One point left open, one closed the same day

- **Closed on 2026-11-07, reversing the paragraph this bullet used to hold.** An unkeyed language, and `default` with it, takes a fallback icon after all, and the glyph is Bootstrap Icons' `code-slash` rather than the `document.svg` this bullet rejected. What the rejection rested on still stands and is what picked the glyph: `document.svg` would say "file" where the window already says it, and a `default` bar is not only an author's bare fence but also the merged output of a chunk whose code is hidden. A `</>` says "code" instead, which is true of both, and it is the glyph Quarto already draws on its own `code-tools` button on the same page, so the page gains no new vocabulary. The mechanism, the `mask-image` it needs, why no baked colour serves the three surfaces, and the `background-color` regression the first delivery shipped are in the `html` paragraph of `CLAUDE.md` at `b28c41a`; the provenance and its refresh procedure are in `icons/BootstrapIcons.LICENSE`.
- Whether an author-set `filename` takes an icon resolved by extension. Left as text the same day: the bar already shows `demo.R`, extension included, so an icon adds recognition rather than information, and a suffix list would duplicate `lang_from_ext` of `filters/add-code-files.lua` in a second place able to drift from it. Reachable later in the same file, `.code-with-filename:not(.code-window-auto)` being the measured discriminant between a file name and a language, and `[data-filename$=".R"]` the form.

## The folded chip of `{{< script >}}` takes the same icon, the selectors widening in place, 2026-11-07

Decided with the user the same day, in `/design`, and the measurements of the session that raised it stand as the record below.
The twenty key rules of `icons/code-icons.css` widen on both ends, `:is(.code-with-filename.code-window-auto, body div[data-code-filename])` as the host and `:is(.code-with-filename-file pre strong, details > summary)` as the target, and the geometry rule of `theme-base.scss` and its two `background-size` corrections take the same pair.
Each key is therefore still written once, the gate stays the pseudo-element's own `content`, and the chip of a `{{< script >}}` block carries its language icon between the disclosure arrow and the file path.
The scope stops at `div[data-code-filename]`: an ordinary `code-fold` chip takes nothing.

What the raising session measured, and what need not be measured again:

- The chip is `div[data-code-filename] > details > summary`, computing `display: list-item` and `list-style-type: disclosure-closed`, so the arrow is the `::marker` and sits outside the content box: a `summary::before` lands between the arrow and the text, and `content` there is `none` today.
- `data-filename` is written server-side on the `div.sourceCode` inside the `details`, so `div[data-code-filename]:has([data-filename="r"])` matches without waiting for code-window's script, and `add-code-files.js` assigning `summary.textContent` leaves a pseudo-element alone.
- The summary is a preceding sibling of `.code-with-filename.code-window-auto`, never a descendant, so no rule of `icons/code-icons.css` reaches it as written and no restructuring by that script would make the shipped selectors match. Widening the selectors is the only route found.

### The chip is the only surface a `{{< script >}}` block has

The lot above paints nothing a reader of such a block can see.
`theme-base.scss` sets `.code-with-filename-file { display: none }` inside `body div[data-code-filename]`, so that block's title bar does not exist on screen, and the chip replaces it, docked onto the box by the zeroed corner radii the two rules around it carry.
This decision therefore completes the lot on the one surface it could not reach, rather than adding a second icon anywhere.
Read in the shipped stylesheet on 2026-11-07, not on a render.

### The scope stops there because an ordinary chunk would carry two icons

That `display: none` is scoped to the shortcode's wrapper, so an ordinary `code-fold` chunk keeps its title bar.
Its chip sits outside the code-window wrapper and its bar inside the `details`, so widening the host to `details.code-fold` would show one icon on the chip and a second on the bar as soon as the reader expands, in every consumer document.
That disqualifies the wider scope on the shipped rules rather than on taste, and it supersedes the raising session's own reason, which was that an ordinary chip repeats an obvious language.
The rule is one icon per code window, on whichever surface shows its name.

Nothing of the author-set `filename` point left open above is reopened by this: `add-code-files.lua` writes the language as the CodeBlock's `filename` attribute and the author's `filename=` kwarg onto the Div, so a shortcode chip always keys on the language whatever name it displays.
The whole selector also resolves server-side, the host attribute, the `details` and the keyed `data-filename` all being written by pandoc, so the chip's icon waits for no script.

### One geometry rule serves both surfaces, the coupling being on ratios

The geometry rule widens with the key rules rather than splitting in two, which keeps the count the decision above landed: exactly one rule naming no key.
The brief that raised this framed the shared box as coupling the two chrome surfaces in size for good, and that overstates it twice.
The three declarations were in `em`, so each surface scaled with its own font size rather than with the other's, and both sat at `0.8rem` that day; and a later divergence is one rule split in place, so nothing is foreclosed.
They are in `rem` since the section « The icon stood in place of the language word », which needed a box the bar's own text size could not give, so the box no longer follows either surface's font size and neither label's drop moves it.
Starting shared costs one edit if the chip ever needs its own gap, where starting split costs two rules to keep in step from the first day.
`CLAUDE.md` (at `b28c41a`) classing the filetree box and the code window as one editor chrome is the precedent for a shared ratio.
The two `background-size` corrections widen too, and they are scale-free: a percentage resolves against whatever box it lands in.

### The cross-product has two inert combinations

Writing the host and the target each as an `:is()` is what keeps every key literal written once; a selector list of two full selectors would write each key twice.
The price is that the cross-product names two combinations that match nothing visible: a `details > summary` inside a code-window wrapper, which does not exist, and the hidden title bar inside the shortcode's box, which does match and generates a pseudo-element inside a `display: none` subtree.
They are inert rather than defects, and `:not(div[data-code-filename] *)` on the bar host would remove the second one for no visible gain and a less readable selector.

### Three further routes rejected

- **A chip block of its own in `icons/code-icons.css`**, one rule per key for the second host. Disqualified by the decision above as the duplication it removed, twenty key literals written a second time with the same silent failure mode, a key present in one block and absent from the other.
- **The shortcode emitting the icon as markup inside the summary**, `filetree.lua`'s mechanism transposed, Lua reading the SVG and encoding a data URI. Disqualified by the measurement above: `add-code-files.js` assigns `summary.textContent`, which wipes any element the Lua inserted, and the icon would ship once per occurrence instead of once per document.
- **Doing nothing**, which would win if an existing mechanism covered the need. Disqualified by the hidden title bar: a `{{< script >}}` block has no visible icon at all today, so the gap is a surface the lot never reached rather than a refinement of one it did.

### What this form rests on, beyond the clauses above

No other stylesheet may generate `div[data-code-filename] details > summary::before`, measured absent on 2026-11-07, the counterpart of the clause the title bar already carries.

The requested placement, between the arrow and the path, holds only while the disclosure triangle is a `::marker` outside the summary's content box.
On an engine that renders it as a shadow child inside the summary, the same one whose `summary::-webkit-details-marker` the filetree rules already hide, `::before` lands to the left of the arrow instead of between the two.
Measured on chromium alone, where the summary computes `display: list-item` and `list-style-type: disclosure-closed`; the other engines are untested, Firefox not starting beside a running instance on this machine.
The degradation is two glyphs in the other order, with no text lost.

### What the implementation landed, 2026-11-07

`html` is the one corrected key a chip can never show: `lang_from_ext` of `add-code-files.lua` has no `html` key, so an `.html` file carries no language and the `html` entry of the 117% correction can only ever be read on a title bar whose fence names it.

## The icon stood in place of the language word, decided and reversed on 2026-11-07

**Reversed by the user the same day, before any of it was committed: the language name shows again, and the icon prefixes it.** What reversed it is the icon vocabulary rather than any defect of the technique below: `console.svg` covers `bash`, `sh`, `shell` and `zsh` alike, so an icon alone names a family where the word names the language, and the twenty icons were never built to carry the whole signal. What the clip rule left behind is the flex `pre`, kept because it centres the icon on the label better than a guessed `vertical-align`; the geometry values it brought were kept too. The rest of this section is the record of the route, its two measured defects and the reasoning that picked the clip over `color: transparent` and `visibility: hidden`, which a later attempt at hiding a label anywhere in this theme should read before starting again.

The user decided the same day that the language name is not to show on a code window's title bar, the icon standing for it alone.
The working tree carried their own first form, `color: transparent` on the bar's `pre` under the pair `.code-window-default, .code-window-auto`, and it had two defects a probe read at once.
It reached an author-set `filename` too, that wrapper carrying `code-window-default` without `code-window-auto`, so a bar whose text the author wrote came out empty, no icon being drawn for it either.
And the transparency is reversible by the reader's own environment: a forced-colors mode overrides `color`, so the word returns.

The delivered form hides the label rather than tinting it, and keeps it readable to a screen reader.
A `.code-with-filename.code-window-auto .code-with-filename-file pre` rule of `theme-base.scss` clips the `<strong>` to one pixel under `position: absolute; width: 1px; height: 1px; overflow: hidden; clip-path: inset(50%)`, which is the standard visually-hidden recipe, and makes the `pre` a centred flex line so the icon no longer depends on a text line box it has lost.
`visibility: hidden` was rejected against it on one point only, taking the name out of the accessibility tree where the clip leaves it there, and the language word is the block's only textual signal of its language, a CSS background image carrying none.

The icon host therefore moves from the bar's `<strong>` to its `pre`, in the geometry rule, the two `background-size` corrections and the twenty key rules alike: a pseudo-element of a clipped host is clipped with it.
The chip's half of each `:is()` is untouched, `details > summary` keeping its visible path.
The geometry moves with the host, from `1.25em` of box, `0.5em` of gap and `-0.25em` of shift to `1.35rem`, `0.4rem` and `-0.4rem`: the bar has no text left for an `em` to resolve against, and `vertical-align` is inert on the flex item the icon has become there while it still places the chip's.
The labels shrink in the same pass so the icon leads them, and the values settled after the reversal rather than during it: the chip's own at `0.75rem` and the bar's `pre` at `0.8rem`, which code-window's own `0.8em` on the `<strong>` takes down to 10.24 px. That last one is the smallest text the theme sets anywhere, and it holds its contrast: `#938e87` on the `#212120` bar is 4.96:1, above the 4.5:1 text of that size owes.

What the hiding then exposed is the uncovered language, and it is the reason the base rule exists.
Unconditional hiding over a key set that covers twenty languages leaves every other one with an empty bar, where before the pass the bar fell back to the uppercase word.
Two routes close it. Driving the hiding from the key set needs the twenty-five keys a second time, which is exactly the duplication the section above closed, so it was rejected without being built. Giving every auto bar an icon needs one keyless rule in `icons/code-icons.css`, carrying `content: ""` and `url("document.svg")` ahead of the keyed rules, each of which overrides the image alone.
The second was taken, and its cost was named: an unkeyed language reads as a generic document rather than as its own name, where the word is still in the page for a screen reader and for a text selection.
The base rule outlived the hiding and the glyph did not: `document.svg` behind a `url()` gave way to Bootstrap Icons' `code-slash` behind a `mask-image`, on the reasoning of the bullet « Closed on 2026-11-07 » above, so that cost no longer falls due, the name showing beside the glyph again.

Measured on a three-block probe staged at the repository root, removed once read so the repository carries no trace of it, rendered through the extension and read with `getComputedStyle` in headless chromium: the `python` block answers the 1065-character `python.svg` payload with its `<strong>` at `1px` and `inset(50%)`, the `unkeyed` block the 345-character `document.svg` payload under the same clip, and the `setup.R` block, whose `filename` the probe sets, answers `background-image: none` with its `<strong>` at `auto` width and its text visible.
On `example.qmd` the same probe reads fifteen bars and one chip, `r.svg` on eleven bars and on the chip, `console.svg`, `python.svg`, `database.svg` on one each, every payload distinct.

## The base rule sits inside `@supports (mask-image: none)`, 2026-11-08

The keyless base rule is the one place of this theme where an unsupported property leaves something painted rather than nothing, and that is what the gate closes.
Its `background-image: linear-gradient(currentcolor, currentcolor)` is the ink the mask cuts the glyph out of, so on an engine that drops the four unprefixed `mask-*` declarations the gradient still fills the 1.35 rem box the geometry rule gives it: a solid square in the label colour, on every auto-labelled bar and every chip, where the fallback this note accepts everywhere else is today's bar and no pseudo-element at all.
The reach is wider than the keyed rules' own, and that is the point: those twenty need `:has()` and so Chromium 105, Safari 15.4 or Firefox 121, while the base rule keys on nothing and matches whatever the reader runs, so the square reaches engines the icons never do.
Unprefixed `mask-image` lands at Chromium 120 and Safari 15.4, Firefox having had it since 53, so the exposed set is every Chromium below 120 and every Safari below 15.4.

Gating the whole rule rather than its mask alone is what restores that fallback: `content` goes with it, and a `::before` with no `content` generates no box, so the bar reads exactly as it did before the feature landed.
The twenty keyed rules are untouched and keep working there, each carrying its own `content: ""` and its own `background-image`, their `mask-image: none` being dropped with the rest and costing nothing: so an engine without masking shows the twenty icons and no fallback glyph, which is a strictly better degradation than the square and than nothing.
That is also what makes the per-key `content: ""` load-bearing again rather than redundant with the base rule, which the section « The key set lives once » above states in the form it had before the base rule existed: the base rule gates every surface wherever masking is supported, and each key rule gates its own wherever it is not.
`-webkit-mask-*` was the other route and was rejected on its price, four prefixed declarations in the base rule plus a twenty-first duplicated declaration in each keyed rule, to paint a glyph on Chromium 105 to 119 where the gate costs one wrapper and two lines.

`mask-repeat`, `mask-position` and `mask-size` stay in this file beside the image they qualify, which bends the url/geometry split a second time after `content`, and the reason is that they are not interchangeable with the geometry rule's own `background-*` triplet: the fallback glyph is the mask, so **its sizing knob is `mask-size` here**, where every keyed icon's is the `background-size` of `theme-base.scss`.
An ink correction for `code-slash.svg` written beside the `117%` and the `88%` of that file would therefore be inert, and that, rather than tidiness, is what a reader has to know before moving the three.

Verified on a render of `example.qmd` the same day: the compiled bundle carries one `@supports (mask-image: none)` block, the `code-slash` payload inlined inside it as the single `mask-image: url(` of the whole output, the twenty `mask-image: none` still in place and the 37 key occurrences unchanged.
The CSS gate of `rules/css.md` passes on the file, `stylelint --fix`, `prettier --write` and the validating `stylelint` each clean.
The one claim resting on compatibility data rather than on a measurement here is the Chromium version boundary: no engine of that vintage is installed on this machine.
