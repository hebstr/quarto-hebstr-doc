local lu = require("luaunit")
local support = require("support")

local FILTER = "_extensions/hebstr-doc/filters/code-fold-window.lua"

local HTML = { formats = { html = true } }

local function opener(tag)
  return pandoc.Plain({
    pandoc.RawInline("html", (tag or '<details class="code-fold">') .. "\n<summary>"),
    pandoc.Str("Code"),
    pandoc.RawInline("html", "</summary>"),
  })
end

local function titlebar()
  return pandoc.Div({ pandoc.Plain({ pandoc.Str("r") }) }, pandoc.Attr("", { "code-with-filename-file" }))
end

local function folded_window(tag)
  local scaffold = pandoc.Div({
    opener(tag),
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
  lu.assertEquals(#window.content, 2)
  lu.assertTrue(window.content[1].classes:includes("code-with-filename-file"))
  lu.assertEquals(window.content[2].t, "CodeBlock")
  lu.assertEquals(out.content[3].text, "</details>")
end

function TestCodeFoldWindow:test_every_opener_quarto_writes_is_lifted()
  local f = support.load_filter(FILTER, HTML)
  for _, tag in ipairs({
    '<details open class="code-fold">',
    '<details class="code-fold hidden">',
    '<details open class="code-fold hidden">',
  }) do
    local out = f.Div(folded_window(tag))
    lu.assertNotNil(out, tag)
    lu.assertEquals(out.content[1], opener(tag))
    lu.assertTrue(out.content[2].classes:includes("code-with-filename"))
  end
end

function TestCodeFoldWindow:test_a_details_of_another_class_is_left_alone()
  local f = support.load_filter(FILTER, HTML)
  for _, tag in ipairs({ '<details class="code-folder">', '<details class="callout">', "<details>" }) do
    lu.assertNil(f.Div(folded_window(tag)), tag)
  end
end

function TestCodeFoldWindow:test_an_unfolded_window_is_left_alone()
  local f = support.load_filter(FILTER, HTML)
  local window = pandoc.Div({ titlebar(), pandoc.CodeBlock("x") }, pandoc.Attr("", { "code-with-filename" }))
  lu.assertNil(f.Div(window))
end

function TestCodeFoldWindow:test_a_window_holding_more_than_its_scaffold_is_left_alone()
  local f = support.load_filter(FILTER, HTML)
  local window = folded_window()
  window.content:insert(pandoc.Div({ pandoc.Para({ pandoc.Str("note") }) }))
  lu.assertNil(f.Div(window))
end

function TestCodeFoldWindow:test_a_scaffold_without_a_fold_is_left_alone()
  local f = support.load_filter(FILTER, HTML)
  local scaffold = pandoc.Div(
    { titlebar(), pandoc.CodeBlock("x"), pandoc.RawBlock("html", "</details>") },
    pandoc.Attr("", { "quarto-scaffold" })
  )
  lu.assertNil(f.Div(pandoc.Div({ scaffold }, pandoc.Attr("", { "code-with-filename" }))))
end

function TestCodeFoldWindow:test_a_fold_without_its_closer_is_left_alone()
  local f = support.load_filter(FILTER, HTML)
  local window = folded_window()
  window.content[1].content:remove()
  lu.assertNil(f.Div(window))
end

function TestCodeFoldWindow:test_a_fold_outside_a_scaffold_is_left_alone()
  local f = support.load_filter(FILTER, HTML)
  local window = folded_window()
  window.content[1] = pandoc.Div(window.content[1].content, pandoc.Attr("", { "cell" }))
  lu.assertNil(f.Div(window))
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
