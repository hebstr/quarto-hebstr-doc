# DESIGN-RENDER-PROBES.md

The `tests/*.sh` probes render a fixture through a real `quarto render` and assert on the output.
Each one covers what the luaunit suite cannot prove: that the shape a filter handles still reaches it inside Quarto's pipeline.
The harness rules they share are in `AGENTS.md` « Validation ».
Each probe renders from inside a `mktemp -d` holding a copy of `_extensions/`, its fixture and the sidecars the fixture reads, the shape of `tests/run.sh` in `mcanouil/quarto-code-window`: with no `_quarto.yml`, Quarto resolves `_extensions/` beside the input only (DESIGN-DOCS-SITE.md), and a directory outside the tree leaves nothing behind a probe killed past its trap.
`_extensions/` (2.1 MB) is copied rather than linked so that no probe rests on Quarto following a symlink, which code-window's harness reports it does not do before a pre-render script; the `figure-pair.sh` project case keeps its `../_extensions` link, which points at that copy.
`fonts-svg.sh` keeps its work directory when its assertions fail and prints the path of the rendered page.

## `anx-float.sh`

The Lua suite proves that `filters/crossref-anx.lua` retypes a float handed to it, not that the float ever reaches the filter.
Two undocumented upstream behaviours stand in between: the knitr engine builds a float only from a label matching `^#?(fig|tbl)-`, which is why the carrier prefix exists, and the `FloatRefTarget` node is mutable at pre-quarto and nowhere later.
The custom-type and caption-position conditions count occurrences instead of testing presence: the hand-written `#anx-manual` div needs no filter, so one annexe out of three answering is what a lost filter looks like.

## `docx-template.sh`

The Lua suite proves that `filters/docx-caption.lua` restyles a caption handed to it, not that a caption ever reaches it.
That rests on two undocumented Quarto behaviours: floats are rendered before the post-render stage, and their caption opens on a raw `<w:pPr>` naming `ImageCaption`.
A change to either leaves the render green while every caption falls back to that raw paragraph.
What the assertions of `tests/docx-template-assert.py` rest on is in DESIGN-DOCX-TEMPLATE.md « What the probe's conditions rest on ».

## `figure-pair.sh`

The Lua suite proves that `filters/figure-pair.lua` pairs an Image handed to it.
It cannot prove that the Image Quarto hands a post-quarto filter inside a sub-captioned layout still carries a `src` the twin can be looked up from, nor that the pair keeps one numbered figure and its cross-reference.
Quarto runs pandoc from the document's own directory (measured on 2026-12-13, Quarto 1.11.9), so a twin looked up against the working directory passes this probe too: only `test_the_twin_is_looked_up_beside_the_document_not_the_working_directory` tells the two apart.
Staging also puts the document at the project root, where a path relative to the root and one relative to the document are the same path.
The second scenario therefore stages a throwaway project with the document one level down and the figure written relative to the root, the shape of a project rendering with `execute-dir: project`, which the first scenario cannot tell from a document at the root.
