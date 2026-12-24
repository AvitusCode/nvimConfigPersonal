-- nvim --clean -l tests/cpp_selection.lua
vim.opt.rtp:prepend(vim.fn.getcwd())
local select_server = require("core.cpp").select_server

for _, preference in ipairs({ "auto", "clice", "clangd" }) do
  assert(select_server(preference, true, true) == (preference == "clangd" and "clangd" or "clice"))
  assert(select_server(preference, false, true) == "clangd")
  assert(select_server(preference, false, false) == nil)
end
assert(select_server("auto", true, false) == "clice")
assert(select_server("clice", true, false) == "clice")
assert(select_server("clangd", true, false) == nil)
assert(not pcall(select_server, "both", true, true))
print("C/C++ selection checks passed")
