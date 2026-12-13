local function opens_fold(block)
  if block == nil or block.t ~= "Plain" or #block.content == 0 then
    return false
  end
  local raw = block.content[1]
  return raw.t == "RawInline" and raw.format == "html" and raw.text:match('^<details[^>]* class="code%-fold[ "]') ~= nil
end

local function closes_fold(block)
  return block ~= nil
    and block.t == "RawBlock"
    and block.format == "html"
    and block.text:match("^</details>%s*$") ~= nil
end

local function hoist_fold(window)
  if not window.classes:includes("code-with-filename") or #window.content ~= 1 then
    return nil
  end
  local scaffold = window.content[1]
  if scaffold.t ~= "Div" or not scaffold.classes:includes("quarto-scaffold") then
    return nil
  end
  local inner = scaffold.content
  if #inner < 3 or not opens_fold(inner[1]) or not closes_fold(inner[#inner]) then
    return nil
  end
  local body = pandoc.Blocks({})
  for i = 2, #inner - 1 do
    body:insert(inner[i])
  end
  window.content = body
  scaffold.content = pandoc.Blocks({ inner[1], window, inner[#inner] })
  return scaffold
end

if not quarto.doc.is_format("html") then
  return {}
end

return {
  { Div = hoist_fold },
}
