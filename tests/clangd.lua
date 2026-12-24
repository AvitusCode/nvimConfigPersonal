-- Run with the full config and clangd on PATH.
local dir = vim.fn.tempname()
vim.fn.mkdir(dir)
local source = vim.fs.joinpath(dir, "test.cpp")
local header = vim.fs.joinpath(dir, "test.h")
vim.fn.writefile({ '#include "test.h"' }, source)
vim.fn.writefile({ "#pragma once" }, header)
vim.cmd.edit(source)
assert(vim.wait(5000, function()
  return #vim.lsp.get_clients({ bufnr = 0, name = "clangd" }) > 0
end), "clangd did not attach")
vim.cmd.normal(vim.keycode("<F4>"))
assert(vim.wait(3000, function()
  return vim.api.nvim_buf_get_name(0) == header
end), "F4 did not open the header")
vim.fn.delete(dir, "rf")
print("Header switch passed")
