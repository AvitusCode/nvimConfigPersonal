-- Run from the config root with nvim --clean -l tests/config.lua.
vim.opt.rtp:prepend(vim.fn.getcwd())
local lazy = vim.fs.joinpath(vim.fn.stdpath("data"), "lazy")
for _, plugin in ipairs({ "cmp-nvim-lsp", "nvim-treesitter" }) do
  vim.opt.rtp:append(vim.fs.joinpath(lazy, plugin))
end

require("core.configs")
local errors = {}
for _, name in ipairs({ "clice", "clangd", "gopls", "pyright", "jsonls", "neocmake" }) do
  local config = vim.lsp.config[name]
  if not (config.cmd and config.cmd[1] and config.filetypes and config.filetypes[1]) then
    table.insert(errors, name .. " missing command or filetypes")
  end
end
local spec = require("plugins.treesitter")
if type(spec.config) ~= "function" then
  table.insert(errors, "missing Tree-sitter setup")
else
  spec.config()
  spec.config()
  vim.bo.filetype = "lua"
  assert(vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()])
end
assert(#errors == 0, table.concat(errors, ", "))
assert(vim.lsp.config.clice.capabilities.textDocument.completion.completionItem.snippetSupport)
assert(vim.lsp.config.clangd.capabilities.textDocument.completion.completionItem.snippetSupport)
assert(#vim.api.nvim_get_autocmds({ group = "UserLspConfig" }) == 1)
print("Config checks passed")
