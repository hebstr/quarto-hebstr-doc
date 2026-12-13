# DESIGN-GT-FIT.md

`filters/gt-fit.html`, wired in `include-after-body` (2026-11-16, brief from `eds-prise`, whose `.agents/design/DESIGN-RENDU.md` « HTML tables » holds the decision).

## What it does

- Each `table.gt_table` takes `zoom = min(1, box / declared)`, `declared` being its computed width as `declaredWidth` reads it.
- `box` is `clientWidth` of the table's parent, the `div` gt writes with `overflow-x:auto;width:100%`; `zoom` on the table does not change it.
- A `.panel-tabset` pane not yet shown has a box of 0 and is skipped; the `ResizeObserver` on the parent scales it once visible.

## Why the declared width is read on each pass, not cached once

The brief said to cache it.
A cache froze a percent-width table (`table.width = gt::pct(80)`): the first read gave 80 % of the box at load (654 px at a 1440 px window), and at 700 px the table was scaled by 556 / 654 and filled the box instead of staying at 80 % (measured 2026-11-16, probe at 1440 then 700 px).
The feedback the cache guarded against is the zoom read back into its own input, which `declaredWidth` removes by neutralising the inline `zoom` and `max-width`, reading and restoring them in one synchronous block: no frame is painted between the two writes.
The read forces one layout per observed table per resize.

## Measured 2026-11-16, headless Chromium 157

- Probe document: a `px(1100)` table, a `px(400)` one, a `pct(80)` one and a `px(1100)` one in the second tab of a tabset.
  - Windows of 1100, 1280, 1440 and 1920 px: the 1100 px table fills the box exactly (`scrollWidth == clientWidth`, zoom 0.525, 0.607, 0.735, 0.737); the 400 px and `pct(80)` tables keep zoom 1.
  - Live resize 1440, 700, 1440 px: zoom 0.744, 0.505, 0.744; the `pct(80)` table follows its box (654, 445, 654 px).
  - Tab pane shown by a click: the hidden table scales to its box at 1100, 1280 and 1920 px.
- Real report `eds-prise/docs/csi/…html` (script injected by `eval`, the report predating the extension release): 14 gt tables, no overflow at any of the four widths.
  - 14 tables scaled at 1100 px, 12 at 1280 px, 3 (920, 950, 1100 declared) at 1440 and 1920 px.
- Driver: `.agents/screenshots/gtfit/cdp.mjs` (real time, CDP) with the fixture `gt-fit-probe.qmd`, staged at the repo root to render.

## Probe trap

`--virtual-time-budget` runs no rendering frame (`requestAnimationFrame` counted 0 over 3 s), so a `ResizeObserver` callback never fires there: a tab or resize check under it reports the script as broken, intermittently.
Load-time scaling is measurable under virtual time; anything an observer delivers needs the CDP driver.

## Not tested

- Firefox (cannot start under the agent's sandbox): `zoom` there is unmeasured; if ignored, the table is compressed as before.
- Dark scheme, print (the box in a print layout and `beforeprint` are not handled), `lightbox: true`, a navbar site.
- A render probe in CI: undecided. The silent failure is gt moving to `width: 100%` plus a colgroup, which makes the script inert.
