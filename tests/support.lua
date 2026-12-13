local M = { deps = {}, warnings = {} }

local function make_quarto(opts)
  return {
    doc = {
      is_format = function(f)
        return (opts.formats or {})[f] or false
      end,
      add_html_dependency = function(dep)
        M.deps[#M.deps + 1] = dep
      end,
      input_file = opts.input_file,
    },
    log = {
      warning = function(msg)
        M.warnings[#M.warnings + 1] = msg
      end,
    },
    project = { directory = opts.project_dir },
    DecoratedCodeBlock = function(node)
      return pandoc.Div({ node.code_block }, pandoc.Attr("", { "decorated-code-block" }, { filename = node.filename }))
    end,
    utils = {
      as_inlines = function(obj)
        local t = pandoc.utils.type(obj)
        if t == "Inlines" then
          return obj
        elseif t == "Inline" then
          return pandoc.Inlines({ obj })
        elseif t == "Block" then
          return pandoc.utils.blocks_to_inlines({ obj })
        elseif t == "Blocks" then
          return pandoc.utils.blocks_to_inlines(obj)
        end
        return pandoc.Inlines(obj or {})
      end,
      as_blocks = function(obj)
        local t = pandoc.utils.type(obj)
        if t == "Blocks" then
          return obj
        elseif t == "Block" then
          return pandoc.Blocks({ obj })
        elseif t == "Inline" then
          return pandoc.Blocks({ pandoc.Plain({ obj }) })
        elseif t == "Inlines" then
          return pandoc.Blocks({ pandoc.Plain(obj) })
        end
        return pandoc.Blocks(obj or {})
      end,
    },
  }
end

function M.load_shortcode(relpath, opts)
  opts = opts or {}
  M.deps, M.warnings = {}, {}
  _G.quarto = make_quarto(opts)
  PANDOC_SCRIPT_FILE = opts.script_file
  return dofile(relpath)
end

function M.load_filter(relpath, opts, pass)
  return M.load_shortcode(relpath, opts)[pass or 1]
end

function M.args(...)
  local out = {}
  for _, s in ipairs({ ... }) do
    out[#out + 1] = pandoc.Inlines({ pandoc.Str(s) })
  end
  return out
end

function M.kwargs(tbl)
  local out = {}
  for k, v in pairs(tbl or {}) do
    out[k] = pandoc.Inlines({ pandoc.Str(v) })
  end
  return out
end

return M
