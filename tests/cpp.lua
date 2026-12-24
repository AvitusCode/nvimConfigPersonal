-- Run with the full config and the selected server on PATH.
local expected = vim.env.TEST_CPP_SERVER or "clangd"
local dir = vim.fn.tempname()
vim.fn.mkdir(dir)
local source = vim.fs.joinpath(dir, "test.cpp")
local header = vim.fs.joinpath(dir, "test.hpp")
vim.fn.writefile({ '#include "test.hpp"', "int main() { return answer; }" }, source)
vim.fn.writefile({ "#pragma once", "constexpr int answer = 42;" }, header)
vim.fn.writefile({ vim.json.encode({
  { directory = dir, file = source, arguments = { "g++", "-std=c++23", "-c", source } },
}) }, vim.fs.joinpath(dir, "compile_commands.json"))

assert(vim.lsp.is_enabled(expected), "expected " .. expected)
assert(not vim.lsp.is_enabled(expected == "clangd" and "clice" or "clangd"))

---@param target string
local function switch(target)
  assert(vim.wait(10000, function()
    return #vim.lsp.get_clients({ bufnr = 0, name = expected }) == 1
  end), expected .. " did not attach")
  assert(#vim.lsp.get_clients({ bufnr = 0 }) == 1, "multiple servers attached")
  vim.cmd.normal(vim.keycode("<F4>"))
  assert(vim.wait(5000, function()
    return vim.api.nvim_buf_get_name(0) == target
  end), "F4 did not open " .. target)
end

vim.cmd.edit(source)
switch(header)
switch(source)
vim.fn.delete(dir, "rf")
print(expected .. " attachment and F4 round trip passed")
