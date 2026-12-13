# DESIGN-HTML-CHROME.md

The page chrome of the HTML format that a script builds at runtime or a calibration pins: the left rail of `filters/toggle-position.html` and the header of a `callout-style-simple` callout.
Moved out of `AGENTS.md` on 2026-12-13, which keeps the rules; the values are read in `theme-base.scss` and the script, and this note holds what they cannot carry.

## The left rail

- The rail lives in the 4.5 rem left page gutter of the grid (`$grid-page-gutter-start` and `-end`), which leave the body gutters at `gutter-width`'s 3 rem: a wider rail means a wider page gutter, which narrows the text column (the title card goes from 856 to 808 px at 1440 px, measured).
- `sidebar-width` is not that column: a standalone document has no docked sidebar and the grid reserves only 14 % of it on each side.
- The script adds `aria-label` to the toggle only when Quarto gives none, which was the case at the former `quarto-required` floor 1.9.36 (a bare link) and is not on 1.11; the 1.10.19 floor of 2026-12-14 is unmeasured.
  Quarto 1.11's emptied `.quarto-color-scheme-toggle-container` is `hidden` while the toggle sits in the rail: an empty banner otherwise.
- The Word and PDF icons are keyed Font Awesome glyphs from the shipped solid font, to match the toggle; any other `format-links` icon stays Bootstrap Icons.
- Below 768 px the toggle and the links sit inside the right padding of the title card, with no margin of their own: the page gutters shrink there to 1 rem, so a gutter change moves both `right` values with it.
  The toggle takes the rail toggle's look through `.quarto-color-scheme-toggle.top-right` because Quarto's own colour is near-black on the dark card and its `top` and `right` are in `em`; `inline-flex` makes the sun and the moon share one box.
  The gutter override is one `!important` `.page-columns` rule: Quarto's `max-width: 767.98px` block lists eleven selectors over three rules, and one `!important` rule survives a new `body` class combination where a copy of the list would not.
- Measured by CDP at 320, 360, 420 and 767 px with `Emulation.setDeviceMetricsOverride` (`mobile: true`), driver `.agents/screenshots/mobile/m.mjs`: the column is the window minus 32 px and `scrollWidth` equals the window from 360 px up.
- What stays unchecked: `PLAN.md`, item « Toggle and format links in a fixed left rail ».

## The callout header

- The toggle's top margin is `0.4rem` minus the `0.25rem` of Bootstrap's `py-1` on `.callout-btn-toggle` minus a `0.1rem` optical lift: the shipped font sits its text 1.5 px above its line box's centre (ink measured at ×4 on 2026-11-19, `.agents/screenshots/calloutprobe/measure.py`).
- Rejected: a `currentcolor` mask chevron with a thicker stroke, drawn and measured, then dropped by the user.
