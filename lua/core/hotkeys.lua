local api = vim.api
local M = {}

---@return vim.api.keyset.win_config
local function layout()
  local columns = vim.o.columns
  local rows = vim.o.lines - vim.o.cmdheight
  local width = math.max(1, math.min(80, columns - 4))
  local height = math.max(1, math.min(32, rows - 4))
  return {
    relative = "editor",
    width = width,
    height = height,
    row = math.max(0, math.floor((rows - height - 2) / 2)),
    col = math.max(0, math.floor((columns - width - 2) / 2)),
    border = "rounded",
    title = " Hotkeys ",
    title_pos = "center",
    footer = width >= 40 and " / Search   e Edit   q or Esc Close " or " /   e   q ",
    footer_pos = "center",
  }
end

---Show the latest saved guide in a disposable, searchable window.
---@return nil
function M.open()
  if vim.b.hotkeys_guide then
    return
  end
  local path = vim.fs.joinpath(vim.fn.stdpath("config"), "doc", "hotkeys.txt")
  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok then
    vim.notify("Cannot read " .. path, vim.log.levels.ERROR)
    return
  end

  local buf = api.nvim_create_buf(false, true)
  vim.b[buf].hotkeys_guide = true
  vim.bo[buf].bufhidden = "wipe"
  api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false

  local ns = api.nvim_create_namespace("Hotkeys")
  api.nvim_set_hl(0, "HotkeysSection", { default = true, link = "Title" })
  api.nvim_set_hl(0, "HotkeysKey", { default = true, link = "Special" })
  for i, line in ipairs(lines) do
    local heading = line:match(" ~$")
    local key = line:match("^  (.-)  +%S")
    if heading or key then
      api.nvim_buf_set_extmark(buf, ns, i - 1, 0, {
        end_col = heading and #line or #key + 2,
        hl_group = heading and "HotkeysSection" or "HotkeysKey",
      })
    end
  end

  local config = layout()
  config.style = "minimal"
  local win = api.nvim_open_win(buf, true, config)
  vim.wo[win].wrap = true
  vim.wo[win].linebreak = true
  vim.wo[win].cursorline = true
  vim.wo[win].foldenable = false

  local group = api.nvim_create_augroup("HotkeysGuide", { clear = true })
  api.nvim_create_autocmd("VimResized", {
    group = group,
    callback = function()
      api.nvim_win_set_config(win, layout())
    end,
  })
  api.nvim_create_autocmd("BufWipeout", {
    group = group,
    buffer = buf,
    once = true,
    callback = function()
      api.nvim_del_augroup_by_id(group)
    end,
  })

  local function close()
    api.nvim_win_close(win, true)
  end

  api.nvim_create_autocmd("WinLeave", { group = group, buffer = buf, once = true, callback = close })
  for _, key in ipairs({ "q", "<Esc>", "<leader>?" }) do
    vim.keymap.set("n", key, close, { buffer = buf, desc = "Close hotkey guide" })
  end
  vim.keymap.set("n", "e", function()
    local row = api.nvim_win_get_cursor(win)[1]
    close()
    vim.cmd.split(vim.fn.fnameescape(path))
    api.nvim_win_set_cursor(0, { math.min(row, api.nvim_buf_line_count(0)), 0 })
  end, { buffer = buf, desc = "Edit hotkey guide" })
end

return M
