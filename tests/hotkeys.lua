-- Run with nvim --headless -i NONE -n '+lua dofile("tests/hotkeys.lua")' +qa!
local api = vim.api
local original = api.nvim_get_current_win()
api.nvim_buf_set_lines(0, 0, -1, false, { "unsaved code" })
api.nvim_win_set_cursor(0, { 1, 3 })
local function check_closed(buf)
  assert(not api.nvim_buf_is_valid(buf))
  assert(api.nvim_get_current_win() == original)
  assert(api.nvim_get_current_line() == "unsaved code" and vim.bo.modified)
  assert(vim.deep_equal(api.nvim_win_get_cursor(0), { 1, 3 }))
end

for _, key in ipairs({ "q", "<Esc>", " ?" }) do
  vim.cmd.normal({ " ?", bang = false })
  local buf = api.nvim_get_current_buf()
  assert(api.nvim_win_get_config(0).relative == "editor")
  assert(not vim.bo.modifiable and not vim.bo.buflisted)
  vim.cmd.Hotkeys()
  assert(api.nvim_get_current_buf() == buf, "duplicate guide")
  api.nvim_exec_autocmds("VimResized", {})
  vim.cmd.normal(vim.keycode(key))
  check_closed(buf)
end

vim.cmd.Hotkeys()
local buf = api.nvim_get_current_buf()
local row = vim.fn.search("Space ff")
assert(row > 0)
vim.cmd.normal("e")
assert(vim.fs.basename(api.nvim_buf_get_name(0)) == "hotkeys.txt")
assert(api.nvim_win_get_cursor(0)[1] == row and vim.bo.modifiable)
vim.cmd.close()
check_closed(buf)
vim.cmd.Hotkeys()
buf = api.nvim_get_current_buf()
api.nvim_set_current_win(original)
check_closed(buf)
print("Hotkey guide checks passed")
