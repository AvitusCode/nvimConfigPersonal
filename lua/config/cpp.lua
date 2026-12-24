---@class CppConfig
---@field server "auto"|"clice"|"clangd"

---@type CppConfig
return {
  server = "auto", -- Prefer clice when installed, otherwise use clangd.
}
