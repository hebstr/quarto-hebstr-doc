local lu = require("luaunit")
local support = require("support")

local FILTER = "_extensions/hebstr-doc/filters/code-fold-window.lua"

local HTML = { formats = { html = true } }

local function opener()
  return pandoc.Plain({
    pandoc.RawInline("html", '<details class="code-fold">\n<summary>'),
    pandoc.Str("Code"),
    pandoc.RawInline("html", "</summary>"),
  })
end

local function titlebar()
  return pandoc.Div({ pandoc.Plain({ pandoc.Str("r") }) }, pandoc.Attr("", { "code-with-filename-file" }))
end

local function folded_window()
  local scaffold = pandoc.Div({
    opener(),
    titlebar(),
    pandoc.CodeBlock("x <- 1", pandoc.Attr("", { "r" })),
    pandoc.RawBlock("html", "</details>"),
  }, pandoc.Attr("", { "quarto-scaffold" }))
  return pandoc.Div({ scaffold }, pandoc.Attr("", { "code-with-filename", "code-window-auto" }))
end

TestCodeFoldWindow = {}

function TestCodeFoldWindow:test_the_fold_moves_outside_the_window()
  local f = support.load_filter(FILTER, HTML)
  local out = f.Div(folded_window())
  lu.assertEquals(out.t, "Div")
  lu.assertTrue(out.classes:includes("quarto-scaffold"))
  lu.assertEquals(#out.content, 3)
  lu.assertEquals(out.content[1], opener())
  local window = out.content[2]
  lu.assertTrue(window.classes:includes("code-with-filename"))
  lu.assertTrue(window.classes:includes("code-window-auto"))
  lu.assertTrue(window.content[1].classes:includes("code-with-filename-file"))
  lu.assertEquals(window.content[2].t, "CodeBlock")
  lu.assertEquals(out.content[3].text, "</details>")
end

function TestCodeFoldWindow:test_an_unfolded_window_is_left_alone()
  local f = support.load_filter(FILTER, HTML)
  local window = pandoc.Div({ titlebar(), pandoc.CodeBlock("x") }, pandoc.Attr("", { "code-with-filename" }))
  lu.assertNil(f.Div(window))
end

function TestCodeFoldWindow:test_a_scaffold_without_a_fold_is_left_alone()
  local f = support.load_filter(FILTER, HTML)
  local scaffold = pandoc.Div({ titlebar(), pandoc.CodeBlock("x") }, pandoc.Attr("", { "quarto-scaffold" }))
  lu.assertNil(f.Div(pandoc.Div({ scaffold }, pandoc.Attr("", { "code-with-filename" }))))
end

function TestCodeFoldWindow:test_a_div_that_is_no_window_is_left_alone()
  local f = support.load_filter(FILTER, HTML)
  local inner = folded_window().content[1]
  lu.assertNil(f.Div(pandoc.Div({ inner }, pandoc.Attr("", { "cell" }))))
end

function TestCodeFoldWindow:test_outside_html_the_filter_is_empty()
  local f = support.load_shortcode(FILTER, { formats = { html = false } })
  lu.assertEquals(#f, 0)
end
