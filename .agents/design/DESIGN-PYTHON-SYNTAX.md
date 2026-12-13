# The Python syntax definition

Decided with the user on 2026-11-07 in `/design` and implemented the same day.
Carries the work `syntax/r.xml` did for R to a second language, the alignment target being the `editor.tokenColorCustomizations` block of the user's Positron profile.
The R precedent, its closed-enum ceiling and its borrowing rule are in the « R syntax definition : why the language is renamed » section of `CLAUDE.md` at `b28c41a` of the notes bundle (`AGENTS.md`, section « Tracking notes »), which this note extends rather than repeats.

## The rule changed on 2026-11-08: the theme carries the editor's colour rather than the nearest one it already had

The first two passes held a bound that reads as a policy and was in fact an assumption: a token could only be moved onto a style the theme **already** painted the right value, so a colour the palette did not hold left the token diverging.
The user overturned it on 2026-11-08, on the precedent of R: the rendered document follows the editor, and a colour the editor uses is a colour the theme takes.
What made it reachable is a measurement of the same day, which found five default styles no language this repository ships ever emits: `dsPreprocessor`, `dsAnnotation`, `dsCommentVar`, `dsInformation` and `dsDocumentation`, checked over R, bash, YAML, SCSS, Lua, SQL and JSON on a fence of each.
Three of the five are used, the last pass of the day handing the braces and the arrow back to a reading that needed no borrowing at all.
`dsAlert` is **not** among them, R and four of the others emitting it on a `TODO`, which is what kept the codetag change of the previous pass on `dsKeyword`.

So the seven syntax hexes became eleven, and the four new ones are the editor's own values rather than a choice: `#F0C674` on `dsPreprocessor`, `#B294BB` on `dsAnnotation`, `#FFCB6B` on `dsInformation`, and `#F77669`, which is not a borrowing but `.ch` leaving the numeric red for the value the editor gives an escape in every language.
The cost is named rather than hidden: a C preprocessor directive or an annotation in some future document would take a Python colour, three borrowings against the one `.re` already carried.
The bar the user set is R's own, measured the same day on `tests/r-syntax-probe.qmd`: once the two corrections of « Two corrections the user's own screenshot forced » are in, every token of that probe resolves to the editor's colour, the brackets included. The reading that had R diverging on its brackets was the model's, not R's.

## The decision: a vendored fork whose every token lands on a style the theme already paints the Positron colour

Provenance, wiring, the basename rule and the twenty-four marked changes are in `_extensions/hebstr-doc/syntax/PythonSyntax.LICENSE`.

```
| What                                          | Pandoc 3.10 today | With the fork   | Positron             |
| --------------------------------------------- | ----------------- | --------------- | -------------------- |
| def                                           | .kw purple bold   | .im gold bold   | #FAD430 bold         |
| import, from, as                              | .im gold bold     | .kw purple bold | #d08aff bold         |
| the name after def, any called name            | bare              | .fu blue        | #90e1ff              |
| @cache                                        | .at white         | .fu blue        | #90e1ff, the @ grey  |
| True, False, None, NotImplemented, Ellipsis   | .va white         | .cn gold bold   | #ffbc6a bold         |
| self, __name__ and the other dunders          | .va white         | unchanged       | #ffffff              |
| the argument comma and the attribute dot      | bare              | .op cyan        | #a2fff6              |
| an ALL_CAPS name                              | bare              | .re gold        | #FAD430              |
| and, is, not, or                              | .kw purple bold   | .op cyan        | #a2fff6              |
| in, where it compares                         | .kw purple bold   | .op cyan        | #a2fff6              |
| in, in a for header                           | .kw purple bold   | .cf purple bold | #d08aff bold         |
| TODO and the five other codetags              | .al               | .kw purple bold | #d08aff bold         |
| an exception name in a call                   | .pp white         | .bu blue        | #90e1ff              |
```

Measured on 2026-11-07 by patching a copy of the upstream file in the scratchpad and rendering a snippet through `quarto pandoc --syntax-definition`, which is sound for this question because what was tested is whether a rule placed before `DetectIdentifier` tokenises at all, never how Quarto resolves a list.
The last five rows come from the pass of 2026-11-08 and are measured through the harness of the next section.
Edge cases checked clean in the same trial: `1.5`, `.25` and `1_000.0` keep `.fl`, `from . import x` and a literal `...` take the operator cyan, `lambda`, `del` and `global` stay purple, and a capitalised name carrying a lowercase letter (`Path`) is not caught by the ALL_CAPS rule, its `[A-Z0-9_]*` only ever matching empty there before the lookahead fails.

## The alignment reference is the whole resolution, not the user's own rules

The base theme, `workbench.colorTheme` being `Tomorrow Night` (`ms-vscode.theme-tomorrowkit`), matters: its own rules are consulted beside the user's and lose only to a user rule of equal or greater specificity, which is how a `support.type` or a `storage.type` the user never named gets a colour at all.

The reference is measured rather than read.
The harness tokenises a snippet with Positron's own `MagicPython.tmLanguage.json` through `vscode-textmate` and `vscode-oniguruma`, then resolves each token against the base theme's rules concatenated with the user's, deepest-scope matching and user-wins-on-a-tie, which is VS Code's own order.
It is a scratchpad tool rather than a repository artefact: nothing here can watch that settings file for drift, which is the drift item of « Open » below, and the tool is thirty lines to rebuild from this paragraph.

A base class reads string green in Positron because `entity.other.inherited-class` sits inside the `String` rule of the settings file, which is a grouping accident rather than an intent, and green on a base class is confusing in a rendered document.

Two rows of the table in the brief of the 2026-11-07 `/design` were wrong and the file governs.
`storage.type.function.python` does not paint `lambda`: the grammar scopes it `storage.type.function.lambda.python`, which that selector does not match under VS Code's segment-prefix rule, so the new list holds `def` alone.
The same reading puts `class` on `storage` rather than on `keyword`.

## Two styles gain a second meaning in prose only, and `.im` is one entry in the user's own settings

The closed token vocabulary means a Python colour can only come from a style some other language also emits, and the cost has to be named per borrowing rather than waved at.
Both of this lot's borrowings cost nothing visually in any language, because the colour is already right on both sides:

- **`.im` becomes "the R namespace and Python's `def`".** Not an analogy: the Positron file holds `entity.name.namespace.r` and `storage.type.function.python` in a single rule entry named "Namespace", at `#FAD430` bold, which is exactly what the theme gives `.im`. Its counterpart is `import`, `from` and `as` moving to `dsKeyword`, which is where the `keyword` entry puts them.
- **`.re` becomes "R's brackets and Python's caps constants".** Both gold, `#fad430` in the theme against `#FAD430` for `constant.other.caps.python`, and neither language emits the other's case. This is the second instance of the precedent `.re` already set, and the `background-color: transparent` reset of `theme-base.scss` keeps covering it.

`dsConstant` is not a borrowing at all.
`r.xml` already puts `TRUE`, `FALSE` and `NULL` on it and Positron paints `constant.language` `#ffbc6a` bold, so Python's language constants arrive at a style that already means what they are.

`.at` is not recoloured, and the fork is what makes that possible.
Positron paints a decorator with `entity.name.function.decorator.python`, the function blue, so moving the `Decorator` item from `dsAttribute` to `dsFunction` aligns it while leaving R's named-argument name white.
The condition of `tests/r-syntax-tokens.sh` that forbids `.at` on the left operand of `==` is therefore never approached.

## The ten unstyled classes come in with this lot because Python emits five of them

The ten were `.al`, `.an`, `.bn`, `.ch`, `.cv`, `.er`, `.in`, `.pp`, `.vs` and `.wa`, of which Python emitted `.ch`, `.pp`, `.vs`, `.bn` and `.al` on 2026-11-07.
Why each grouping holds:

- `.bn` joins `.dv`, `.fl` and `.dt` on the numeric red, which is also what Positron gives `constant.numeric`. `.ch` takes the `#F77669` Positron gives `constant.character.escape`, a language-agnostic scope, so R's escapes align with Python's.
- `.vs` joins `.st` and `.ss` on the string green. MagicPython scopes `r"…"` as `string.regexp` and colours its interior as a regex, the quantifier cyan through `keyword.operator`, a character set orange through `constant.character`, the prefix `#B294BB`. Skylighting hands the whole literal one `.vs`, so the shape cannot be reproduced at all and the green stands as the closest single colour, the user's own `string.regexp` entry being `#80CBC4`.
- `.al`, `.cv` and `.do` take the comment colour, the alert family being comment interior, which also takes the italic off them, Quarto's own highlight stylesheet italicising `.cv` and `.do` where every other token class inherits. Python emits no `.al`: MagicPython gives the six codetags `keyword.codetag.notation.python`, which the user's own `keyword` rule paints `#d08aff` bold, so its comment contexts match a `codetags` list ahead of the `##Comments` include. Every other language keeps the comment colour on a `TODO`, R's own being plain comment in Positron too.
- `.er` and `.wa` take the numeric red.
- `.pp` carries a bare builtin type and a bare exception in `#F0C674`. Positron reads `support.type.exception.python` as the function blue inside a call, through the user's `meta.function-call support.type` entry, and as Tomorrow Night's `#F0C674` bare in an `except` clause; the rule order splits the two, and `.pp` is what the bare form lands on. A C preprocessor directive in another language takes that gold with it.

## The upstream file declares no licence, and the attribution says so rather than choosing one

The three measured facts and the attribution are in `syntax/PythonSyntax.LICENSE`.
The conservative alternative, assuming GPL v2 by analogy with `r.xml` and shipping its text, was weighed with the user and rejected on 2026-11-07 because it states upstream's terms more definitely than upstream does.

## The refresh is a hand diff, and this is what it must preserve

The procedure and its order of fragility are in `syntax/PythonSyntax.LICENSE`.
One constraint that order leaves out: the three split lists (`def` out of `defs`, the five language constants out of `specialvars`, `in` out of `operators`) are re-split on each refresh, upstream adding items to them over time.

## Two corrections the user's own screenshot forced, and the model that survived them

Everything above was read off the settings file and the grammars.
On 2026-11-08 the user sent a screenshot of the editor itself, and sampling its pixels overturned two things the model had been asserting all day.

**An unmatched token inherits, it does not fall to the base theme's foreground.**
VS Code builds a token's style scope by scope: a scope matching no rule takes the style of the scope beneath it in the stack, so `punctuation.separator.annotation.result.python` inherits from `meta.function.python`, which inherits from `source.python`, which the user's `Variable` rule paints `#ffffff`.
Measured on the screenshot: `->`, the annotation colon and the text inside an f-string placeholder are all `#ffffff`, where the model had them at Tomorrow Night's `#C5C8C6`.
That is why `->` is now left untokenised rather than carried on a borrowed style, and why a whole row of the "stays divergent" table turned out never to have been divergent.

**A bracket is not a TextMate token at all.**
`editor.bracketPairColorization.enabled` defaults on, and it paints each bracket by its pair's nesting depth over whatever colour the token carries: level 1 is gold, and the sampled `(`, `)`, `{` and `}` all read `#f9d71f` against a `#FFD700` default and the `#fad430` of `.re`, indistinguishable at that precision.
So Python's brackets take `dsRegionMarker` like R's, and the f-string placeholder's braces with them, which is also what takes the italic off them: Quarto's highlight stylesheet italicises `.cv` and `.do`, and nothing of Python lands there any more.
The borrowing R was already paying for brackets is therefore not a divergence the fork introduced: it is the editor's own behaviour, read correctly for the first time.

With both corrections, R's probe diverges nowhere at all and `example.qmd`'s Python fence diverges on the `f` prefix alone.

## The comparator is what makes the alignment checkable at all

The harness of « The alignment reference is the whole resolution » grew a second half on 2026-11-08 and that is what turned a reading of the settings file into a verdict: `compare.py` reads the rendered HTML of a probe, maps each token class to the hex `theme-base.scss` gives it, tokenises the same source through the editor's grammar, and prints only the characters where the two disagree.
A run that prints nothing is an aligned fence.
Two of its properties are the ones to rebuild if it is ever rebuilt: it compares **per character** rather than per token, the two sides segmenting differently (skylighting hands back `f"` as one token where the editor splits the prefix from the quote), and it carries the theme's class-to-hex map by hand, so a change to `theme-base.scss` that the map does not follow reports false divergences.
It also caught the one error that would have invalidated everything: R's grammar in Positron is `positron-r/syntaxes/r.tmGrammar.gen.json`, not the `r/syntaxes/r.tmLanguage.json` of the built-in extension, both registering `source.r`.
Read against the wrong one, R came out diverging on twenty-seven runs, `library` blue and `dplyr::` grey; against the right one, and once the two corrections of the section above were in, it diverges nowhere.
Python has no such ambiguity, one extension contributing `source.python`.
The comparator models bracket colorization as level-1 gold on every bracket character, which is what the theme does too; a document nesting brackets deeply would show the editor's orchid and blue where the render stays gold, and no probe here would see it.

## What the fork leaves out of reach

The bare-versus-called split needs no lookahead: moving the `exceptions` and `builtinfuncs` keyword rules **after** the `Function Name` `RegExpr` lets a called name reach that rule first, so the bare form alone falls through to its own.
The one case it cannot reach is a builtin type passed as a call argument, `isinstance(x, str)`, which the editor reads blue through the `meta.function-call` ancestor where the fork now reads it `#F0C674`; the annotation form is the common one and it is the one that is right.

What stays divergent is of two kinds, and both are the kind R already carries:

```
| Token                                  | Positron | Why it stays                                     |
| -------------------------------------- | -------- | ------------------------------------------------ |
| the f, r, b prefix of a string         | #B294BB  | the upstream rule takes prefix and quote as one   |
| the 0x of a hexadecimal                | #B294BB  | the prefix is inside the literal's own token      |
| a plain string's quotes                | #d9f5dd  | reachable, the String Deliminator item being its  |
|                                        |          | own, and declined with the second tier            |
| a def's parameter comma                | #ffffff  | reachable only by telling a def's parentheses     |
|                                        |          | from a call's, which needs one more context       |
| a base class                           | #c5ff93  | reachable, declined with the second tier          |
| a raw string's regex interior          | #80CBC4  | reachable through the Regex itemDatas, declined   |
| the body of a comment                  | #969896  | refused on a measurement, not deferred: see below |
```

The comment colour is the one row of that table closed against the editor rather than waiting on reach, and the number is what closes it.
`$code-comment-color` is the comment text **and** the background of the code block's `::selection` band, where `--code-foreground-color` white sits on top.
Taking the editor's `#969896` raises the text from 4.57:1 to 5.22:1 on `#262624` and drops that band from 3.32:1 to 2.91:1, under the 3:1 a non-text surface owes (sRGB relative luminance, measured 2026-11-08 on both pairs).
A gain paid by a loss below the bound is not a gain, so the theme keeps `#8d8d8d`.
The route that would take the editor's value is to split the variable, one for the text and one for the band, which changes the public SCSS API and is a decision rather than a correction: it is not to be slipped into a syntax pass.

The editor-side route, six `textMateRules` entries pulling those corners onto the theme's palette instead, was prepared on 2026-11-08 and dropped when the user chose the opposite direction.
It stays the cheaper answer should the question ever reopen: selectors written down to their `.python` segment, `lambda` needing its full `storage.type.function.lambda.python`, and the annotation separator taken in its `.result` form alone.

## The probe's canaries are the tokens pandoc's own definition cannot emit

`tests/python-syntax-tokens.sh` holds the conditions; the silent takeover they watch is in `AGENTS.md` « Syntax definitions », why the probe renders instead of calling `quarto pandoc` in its « Validation », and why it is staged at the root in DESIGN-DOCS-SITE.md.
Its token conditions, like those of `tests/r-syntax-tokens.sh`, match a prefix of the span rather than a whole span: skylighting merges adjacent characters sharing a class, so a closing `))` arrives as one span (measured on 2026-12-13).
`.pp` on a bare `KeyError` is **not** a takeover condition, upstream mapping its own `Exceptions` item to `dsPreprocessor` too, and neither is `.bu` on a bare `len`.
The absence of `.op` on `->`, the twenty-first takeover condition although the test lists it among the `assert no` lines, reddens only against the commit before the previous one, the pass in between having carried the arrow on `.do`: an `assert no` checked against the wrong baseline passes by construction.
The documented fallback, if the takeover ever happens, is the rename-plus-filter route `r.xml` already pays for.

## Rejected

- **Theme only, no fork.** Colouring the ten unstyled classes and stopping is the cheapest half of this lot and it is kept inside the decision, but on its own it leaves six of the seven real divergences in place, every one of them needing a token that does not exist in the output.
- **The class-definition colour through a language-scoped stylesheet rule.** Pandoc writes the language onto both `pre` and `code`, so `code.sourceCode.python span.<class>` is available and would dissolve the closed-enum ceiling for colour purposes entirely. Rejected because it buys one name's colour by making a token class mean two different things depending on the fence language, which no rule of `theme-base.scss` does today and which a reader of that file cannot tell from a mistake. The second half of that objection, that it would answer every future request with one more hex and no bound, fell on 2026-11-08 when the user took four, which a later pass of the same day could reduce precisely because the borrowings landed instead carry one meaning per class across every language; what still holds is the first half.
- **Generating the fork with a counted-substitution script**, on `tools/build_template.py`'s model. That script exists because its artefact is a binary no one can hand-edit and whose abort path truncates a shipped file; `python.xml` is text whose `git diff` against a fetched upstream is legible, so the script would be a mechanism with one consumer every year or two.
- **Putting `dsImport` on the imported module name**, the direct transcription of the R fork's `::` rule. Measured against the settings file, that name is white in the editor, so the rule would create the divergence it looks like it closes.
- **Chasing the Tomorrow Night fallbacks in the extension**, weighed with the user on 2026-11-08 and declined on the morning's reading, then **reversed by the user the same day** and implemented: the objection was four hexes reachable only by recolouring a shared class, and it rested on a search that had looked at the classes the theme already paints rather than at the ones no language emits. Five of the latter exist, which is what made the reversal cheap. What the objection got right survives as the two rows of the table above that no borrowing reaches, `.sc` being R's comma and `.ss` every language's strings.
- **Moving `in` to `dsOperator` with the rest of its list**, which is the one-line form of the same fix. Rejected on the measurement: `for x in y` and a comprehension's `in` are `keyword.control.flow` and read purple in the editor, which is the most common shape of the word, so the cheap version would close four divergences and open one wider.

## Open

- Whether KDE will accept a licence header on `python.xml` is unknown, and until then `LICENSE.md` names the component as undeclared.
- Nothing watches the Positron settings file for drift: if the user retunes a scope there, no probe of this repository sees the theme fall out of alignment. The pass of 2026-11-08 widens that: the reference is now the user's rules **and** `workbench.colorTheme`, so a theme change alone moves it.
- The second tier is scoped and not built: a base class in string green, the `0x` prefix and the regex interior of a raw string, all three reachable, plus a plain string's quotes and a `def`'s parameter comma. The recommendation at the closure of 2026-11-08 is not to build it, and the user closed the lot on it: each item costs one hex or one context for a token that is rare in the documents at hand, and none of them is legible at reading distance as `str` and the braces were. Reopening it needs a document where one of them is actually read wrong, not the list itself.
- Three default styles now carry a Python colour for every language, and nothing watches for the day one of them is emitted elsewhere: the measurement that found them free covers the seven languages this repository's documents use today.
