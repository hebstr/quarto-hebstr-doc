# Named filetree profiles in `filetree.yml`

Decided with the user on 2026-09-26, shipped in v1.6.0 (`e153ca8`).

## A sidecar holds named profiles, and a positional argument picks one

The behaviour is in `README.md` § `filetree` and pinned by `tests/test_filetree.lua`, the old `filetree:` shape by `test_legacy_filetree_key_is_not_a_default`.

## Why a positional argument rather than one shortcode name per profile

The user first proposed `{{< filetree-doc >}}`, one shortcode name per profile. A scratchpad trial on Quarto 1.10.18 showed it works: a shortcode file can read the sidecar when Quarto loads it and return one handler per profile, and `quarto.project.directory` is already set at load time, including for a document in a subdirectory. It was rejected for what it costs:

- Quarto indexes handlers by exact name when it loads the script (`initShortcodeHandlers` and `handlerForShortcode` in `share/filters/main.lua`), and it loads every shortcode file for every document. The sidecar would therefore be read on every render of every document in the project, filetree or not, with parse errors silenced at load time.
- Profile names would come from the default sidecar path alone, so `annotations=` could never make a profile exist: the two mechanisms would contradict each other.
- A mistyped name (`{{< filetree-dco >}}`) hits the unhandled branch of `shortcodeResultAsBlocks`: a generic `Shortcode 'x' not found` warning, and the call copied verbatim into the rendered document (observed in the trial). With a positional argument, the handler reports the missing profile itself and emits nothing.
- The test suite loads the shortcode module without depending on a sidecar; load-time registration would make loading depend on whatever `filetree.yml` sits in the working directory.

The positional form follows the repository's precedent: both shortcodes (`script`, `filetree`) have a fixed name and take arguments, and `annotations=` already selects a configuration. It also follows the Quarto idiom: the built-in `var` shortcode reads `_variables.yml` and selects an entry by positional key. The handler used to ignore positional arguments with a warning ("positional arguments are ignored, use attributes"), and no consumer call passes one (checked on 2026-09-26: md-nesrine's `README.qmd` calls `{{< filetree >}}` bare), so giving the argument a meaning takes nothing away.

## Why profiles do not inherit from `default`

The user's model is Quarto profiles, where `_quarto-<profile>.yml` merges over `_quarto.yml`. That analogy holds for the naming and not for the merge: `paths`, `exclude` and `highlight` are all relative to `root`. A profile with its own `root` that inherited the `paths` of `default` would raise a dead-key warning (`report_dead_keys`) for every inherited key.

## Why `default` rather than keeping `filetree:` as the default block

A backward-compatible layout (`filetree:` as the default, `filetree-<name>:` siblings) was proposed first and rejected by the user: the extension is still in development and every consumer is the user's own, so the `CONTRIBUTING.md` public API surface is not a constraint here.

## The parser change is local to the header match

The `not inside` guard on the header test of `read_raw_config` makes a repeated header of the same profile end the read rather than restart it. A nested layout (`filetree: {default:, doc:}`) would have broken this parser, which ignores indentation depth and would merge the keys of every profile.

## Implementation choices on the points left open

Taken at implementation (2026-09-26 and 2026-09-29) as the conservative reading, not decided by the user, each can be revisited; `tests/test_filetree.lua` pins each: the profile-name pattern, a named profile with no sidecar, a scalar or `false` profile, extra positional arguments, a profile not written as an indented block, an unparsable sidecar.
`read_raw_config` returns whether it entered the block, and the not-a-block warning is conditioned on that rather than on an empty config, which a profile holding only `paths` also produces.

## Open points

- **Open:** migrating `~/Documents/des/eds/eds-prise/filetree.yml` and `~/Documents/services/md-nesrine/filetree.yml` (`filetree:` to `default:`); left to the user, who confirmed on 2026-09-26 that they handle it from those projects.
  Measured 2026-12-12: both sidecars still carry `filetree:`. md-nesrine runs the extension at 1.10.0 and its `README.qmd` calls a bare `{{< filetree >}}`, which therefore renders nothing, with a warning naming the profile `filetree` it found; eds-prise runs 1.14.0 and calls no `{{< filetree`, so its sidecar is dead.
