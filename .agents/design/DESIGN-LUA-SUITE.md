# DESIGN-LUA-SUITE.md

The luaunit suite calls the extension's filters and shortcodes one at a time on hand-built input, outside any render.
`tests/run.lua` requires every `tests/test_*.lua`, and `tests/support.lua` holds what they share.
What it cannot prove, that the shape a filter handles still reaches it inside Quarto's pipeline, is the render probes' part (DESIGN-RENDER-PROBES.md).

## Running the suite

`quarto pandoc lua tests/run.lua`, from the repo root, the first check of `bash tests/all.sh`, which CI runs (`AGENTS.md` « Validation »).
`quarto pandoc` is the pandoc Quarto bundles, the one the extension executes against.
`run.lua` puts its own directory on `package.path`, so the `require` calls resolve, but every filter and fixture path in the tests is relative to the working directory: run from `tests/`, every case errors on `cannot open _extensions/hebstr-doc/filters/…` (measured 2026-12-13).

## How a filter is loaded

A test calls a handler directly rather than through `pandoc.utils.run_lua_filter`: a shortcode handler takes `(args, kwargs, meta)` rather than a document, a filter is driven one AST element at a time, and the Quarto custom nodes (`Callout`, `FloatRefTarget`) do not exist outside Quarto.
`support.load_shortcode` sets the `quarto` global and `PANDOC_SCRIPT_FILE` before the `dofile`, because a filter can read them at load time: `filetree.lua` takes `icon_dir` from the one and `project_dir` from the other.
The `quarto` stub covers only what the filters touch: `doc.is_format` answers from `opts.formats`, so a test picks the branch, and HTML dependencies and warnings are recorded for the assertions.
Where its `utils` helpers diverge from Quarto's own is in DESIGN-DOCX-CALLOUTS.md « What the tests cover, and what the walkthrough of 2026-10-29 added ».
`support.args` and `support.kwargs` hand each argument as `Inlines`, the shape Quarto gives a shortcode handler.

## Custom nodes as bare tables

A Quarto custom node is stood in for by a plain table carrying only the fields its handler reads.
`test_crossref_anx.lua`'s `float()` carries `identifier` and `type`, the one field the handler reads and the two it writes.
`test_docx_callout_flatten.lua`'s `callout()` carries the fields Quarto's `Callout` constructor stores, the handler reading `title` and `content` through `quarto.utils`; the title slot is nil on an untitled callout.
A node the handler builds rather than receives is stubbed by its real shape: `support.lua`'s `quarto.DecoratedCodeBlock` returns a `pandoc.Div` of class `decorated-code-block` carrying `filename`, the scaffold Quarto's own constructor emits, because a plain table placed in the `pandoc.Div` a shortcode returns is silently turned into an empty `Plain` (measured with `quarto pandoc lua`, Quarto 1.11.9).
`test_add_code_files.lua`'s `code_of` descends through Divs to the first block, so a case reads the CodeBlock whether the shortcode wrapped it or not; the wrap itself is asserted by `test_a_labelled_block_is_wrapped_in_its_window_node`, which reads its class and `filename`, and by `test_a_document_that_disables_code_window_gets_no_window`, which reads the type of `.content[1]`, and the absence of `cw-auto` on its `false` case.

## Fixture shapes

- `test_filetree.lua` points `annotations` at `NO_SIDECAR`, a file that does not exist, unless a case names a sidecar. The default, `filetree.yml`, resolves against the working directory, which is the repo root and its own sidecar: every case would inherit its `highlight` and `paths` and fill the warnings with dead-key noise the assertions then sit on. An absent file goes through the same code path with nothing to inherit.
- `test_docx_caption.lua` nests floats and tables inside Divs (`test_a_table_nested_in_divs_leaves_its_wrapper`, `test_a_caption_nested_in_divs_is_found`) because knitr wraps a chunk's output in `.cell` and `.cell-output-display` Divs.
- A fixture changing a Div's classes builds a new Div through `pandoc.Attr`, as `test_code_fold_window.lua`'s `test_a_fold_outside_a_scaffold_is_left_alone` does: a plain table assigned to `.classes` stays a plain table, so a filter's `classes:includes` errors on it where a real Div's classes never would (measured 2026-12-14).
- `test_docx_cell_paragraph.lua`'s `test_trailing_whitespace_is_tolerated` opens on a `<w:p/>` and ends on a newline: a captioned flextable prints its caption as a `w:p` before the `w:tbl`, and the `{=openxml}` block ends on `</w:tbl>` followed by a newline (flextable 0.10.1, measured 2026-12-13).
