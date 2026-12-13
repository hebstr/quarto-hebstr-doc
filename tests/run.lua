local here = (arg and arg[0] or ""):match("^(.*)[/\\]") or "tests"
package.path = here .. "/?.lua;" .. package.path

local lu = require("luaunit")
require("test_add_code_files")
require("test_code_fold_window")
require("test_collab_comments")
require("test_crossref_anx")
require("test_docx_callout_flatten")
require("test_docx_caption")
require("test_docx_cell_paragraph")
require("test_docx_layout_flatten")
require("test_docx_list_style")
require("test_docx_toc_break")
require("test_figure_pair")
require("test_filetree")
require("test_r_syntax")

os.exit(lu.LuaUnit.run())
